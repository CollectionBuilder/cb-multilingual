# CB-multilingual

[English README (README.md)](README.md)

複数の言語で公開するコレクションのための [CollectionBuilder-CSV](https://github.com/CollectionBuilder/collectionbuilder-csv) の「Built On」テンプレートです。

- **画面の言語を選べる**: 画面の文言は、言語ごとに 1 つのファイル（`_data/locale/`）から読みます。英語・日本語・中国語（簡体字・繁体字）・韓国語・スペイン語・ドイツ語が入っています。`_config.yml` の `lang:` で選び、ファイルを 1 つ写せば言語を足せます。
- **複数の言語を同時に作る**: `_config.yml` の `languages:` に並べると、1 つのリポジトリから言語ごとのサイトを作り、メニューに切り替えのリンクを出します。
- **CJK Search（日中韓検索）・Static IIIF・Museum Theme** を組み込み済みです。

デモは英語（サイトの直下）と日本語（`/ja/`）で組み立てます。詳しくは [docs/localization.md](docs/localization.md)（英語）を見てください。

---

## 使い方（3 ステップ）

1. **リポジトリを作る**
   このページ右上の **「Use this template」→「Create a new repository」** を押して新しいリポジトリ（例: `my-collection`）を作り、手元に clone します。
   ```sh
   git clone https://github.com/<あなたのアカウント>/my-collection.git
   cd my-collection
   ```

2. **データを置く（ウォークスルーの 0-2 節と同じ）**
   - `_data/` にメタデータの CSV を置き、`_config.yml` の `metadata:` にファイル名（拡張子なし）を書きます。
   - 手元に画像がある場合は `objects/`（と `objects/small/`、`objects/thumbs/`）に置き、`_data/theme.yml` の `featured-image:` を設定します。
- デモ（`_data/demo-multilingual-metadata.csv`）には、CollectionBuilder-CSV のデモの資料（アイダホ大学。すべての表示の種類を含む）と、東京大学の CJK の資料 11 件（英語の題名と、原文の題名を持つ）を収めています。CJK の各資料で何を確かめるかと、試す検索語は [docs/cjk_test_collection.md](docs/cjk_test_collection.md) にあります。CollectionBuilder-CSV のデモだけにする場合は、`_config.yml` を `metadata: demo-compoundobjects-metadata`、`_data/theme.yml` の `featured-image:` を `demo_033` にします。

3. **手元で動かす・GitHub Pages で公開する**
   - **手元で確認する**（Ruby 3.1 以上）:
     ```sh
     bundle install
     bundle exec jekyll s
     ```
     `http://localhost:4000/` を開くと、CJK 検索・Universal Viewer 表示・モダンテーマ（ダークモード切替・グリッド／リスト切替）が最初から動きます。
     これは最初の言語だけを組み立てます。全言語（`/ja/` を含む）は `bundle exec rake multilingual_serve` で組み立てて出します。
   - **大きい画像の IIIF Level 0 タイルを作る（任意、要 `vips`）**:
     ```sh
     bundle exec rake generate_iiif
     ```
     メタデータ CSV の `object_location` に書かれた手元画像だけを処理し、テンプレートの英語デモ画像は自動でスキップします。
   - **GitHub Pages で公開する**:
     1. `_config.yml` の `url`（`https://<あなたのアカウント>.github.io`）と `baseurl`（`/my-collection`）を設定します。
     2. GitHub リポジトリの **Settings → Pages** で **Source** を **GitHub Actions** にします。
     3. コミットして `main` に push すると、同梱済みの `.github/workflows/pages.yml` が自動でビルド・公開します。

---

## 画面の言語

- `_config.yml`: `lang: en` と、言語の一覧 `languages:`（デモは英語と日本語）。1 言語のサイトなら `languages:` を消します。
- `_data/locale/<lang>.yml`: 画面の文言。言語ごとに 1 ファイル。ファイルに無い項目は英語で出ます。
- `_config.ja.yml`・`pages/about.ja.md`・`_data/locale/ja.yml` の `config_labels`: デモの日本語版の副題、「このサイトについて」、メニューと項目名。
- `bundle exec rake multilingual` で全言語を組み立てます（GitHub Pages の workflow もこれを走らせます）。`bundle exec rake multilingual_serve` で http://localhost:4000/ に出して確かめられます。

## あらかじめ組み込まれているもの

本家の [CollectionBuilder/collectionbuilder-csv](https://github.com/CollectionBuilder/collectionbuilder-csv) に対して、[`build-template.zsh`](https://github.com/nakamura196/cb-ja-demo/blob/main/scripts/build-template.zsh) で次の 3 アドオンと 4 つの初期設定を適用しています。

1. **[cjk-search_cb-add-on](https://github.com/CollectionBuilder/cjk-search_cb-add-on)**（[`cjk_index`](https://rubygems.org/gems/cjk_index) gem の Jekyll プラグインの写しを `_plugins/cjk_index/` に同梱）
   - ビルド時に `_data/config-search.csv` から日中韓の 2 文字 N-gram（bigram）索引を生成します。
   - 旧字・新字（`圖` / `図`）、ひらがな・カタカナ、繁体字・簡体字（`圖說` / `图说`、`variants: [ja, zh-safe]`）を同一視して検索できます。`zh-safe` は `後` / `后` のような日本語で別の字を区別したままにします。中国語のサイトでは `zh` を使います。
2. **[static-iiif_cb-add-on](https://github.com/CollectionBuilder/static-iiif_cb-add-on)**（[`static_iiif`](https://github.com/nakamura196/static_iiif) gem の写しを `_plugins/static_iiif/` に同梱）
   - メタデータ CSV からビルド時に IIIF Presentation 3 マニフェスト（`/iiif/3/<objectid>/manifest.json`）を生成し、`display_template: iiif` で Universal Viewer と Mirador ボタンを表示します。デモでは、`local_chokanzu`（画像 1 枚）と `local_gunpo09`（画像 9 枚）がこの表示で、マニフェストはビルド時に生成されます。ほかの `iiif` の資料は、外部の IIIF サーバのマニフェストを読み込みます。ほかの表示を試すには CSV の `display_template` を書き換えます。
3. **[museum-theme_cb-add-on](https://github.com/CollectionBuilder/museum-theme_cb-add-on)**
   - 白と紺の見た目（サイト名・メニュー・検索欄が 1 行）、`color-mode-toggle: true` による明暗の切り替え、一覧・検索のグリッド／リスト切替、任意のトップページ用レイアウト `home-museum` を備えています。
4. **つまずきを防ぐ初期設定**
   - `.gitignore` から `objects/` を除外済み（手元の画像や IIIF タイルがそのまま `git add` できます）。
   - `_config.yml` に `sass: silence_deprecations: [if-function]` を設定済み（Sass の警告でビルドログが埋まりません）。
   - 開発時（`jekyll s`）のみ `<meta name="referrer" content="no-referrer">` を出力（`localhost` からの Referer を拒否する外部 IIIF サーバの画像もローカルで表示できます）。
   - `.github/workflows/pages.yml`（Actions のコミット SHA 固定・`JEKYLL_ENV: production`）を同梱済み。

### 写したファイル: 直しは元の gem へ

次の 3 つは gem の写しで、`Gemfile` に gem を書かなくても動くように置いています。ここでは直さず、直しは元の gem に送ってください（issue か pull request）。写しは gem の側の道具で写し直します（`--check` で写しが一致しているかを確かめられます）。

| 写し | 版の記載 | 元の gem | gem の道具 |
| --- | --- | --- | --- |
| `_plugins/cjk_index/` | そのフォルダの `README.md` | [cjk_index](https://github.com/nakamura196/cjk_index) | `script/vendor_jekyll.rb` |
| `_plugins/static_iiif/` | そのフォルダの `README.md` | [static_iiif](https://github.com/nakamura196/static_iiif) | `script/vendor_jekyll.rb` |
| `MUSEUM-THEME.md` に並べたテーマのファイル | `MUSEUM-THEME.md` | [cb-museum-theme](https://github.com/nakamura196/cb-museum-theme) | `script/vendor_copy.rb` |

メニューの言語の切り替えは、このテンプレート自身の `_includes/museum-nav-extra.html` にあり、写しには含まれません。プルリクエストのたびに、`copies` のワークフロー（`.github/workflows/copies.yml`）が、それぞれの写しが記載の版と同じかを確かめます。

---

## ライセンス

- コード・テンプレート: [MIT License](LICENSE)
- 文書: [CC BY-SA 4.0](http://creativecommons.org/licenses/by-sa/4.0/)
