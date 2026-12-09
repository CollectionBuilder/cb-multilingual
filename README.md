# CB-multilingual

[日本語 README (README.ja.md)](README.ja.md)

A "Built On" [CollectionBuilder-CSV](https://github.com/CollectionBuilder/collectionbuilder-csv) template for collections in more than one language:

- **Interface in any language**: every word the templates print comes from one file per language in `_data/locale/` (English, Japanese, Simplified Chinese, Traditional Chinese, Korean, Spanish and German included). Set `lang:` in `_config.yml`, or add a language by copying one file.
- **Several languages at once**: list them under `languages:` in `_config.yml` and one repository publishes the site in each, with a language switch in the menu bar.
- **CJK Search**, **Static IIIF** and **Museum Theme** pre-installed, for Chinese, Japanese and Korean collections and IIIF viewers.

The demo is built in English (at the root) and Japanese (at `/ja/`). See [docs/localization.md](docs/localization.md).

---

## Quick Start (3 Steps)

1. **Create your repository**
   Click the green **"Use this template" → "Create a new repository"** button at the top of this page, then clone your new repository:
   ```sh
   git clone https://github.com/<your-account>/<your-repo>.git
   cd <your-repo>
   ```

2. **Add your collection data**
   - Put your metadata CSV in `_data/` and set `metadata:` in `_config.yml`.
   - Put local images (if any) in `objects/` (`objects/small/`, `objects/thumbs/`) and set `featured-image:` in `_data/theme.yml`.
- The demo (`_data/demo-multilingual-metadata.csv`) has the CollectionBuilder-CSV demo items (University of Idaho, every item layout) and 11 CJK items from the University of Tokyo, with English titles and the original-script titles; see [docs/cjk_test_collection.md](docs/cjk_test_collection.md) for what each CJK item tests and the searches to try. To use only the CollectionBuilder-CSV demo, set `metadata: demo-compoundobjects-metadata` in `_config.yml` and `featured-image: demo_033` in `_data/theme.yml`.

3. **Preview locally or publish on GitHub Pages**
   - **Local preview** (requires Ruby 3.1+):
     ```sh
     bundle install
     bundle exec jekyll s
     ```
     Open `http://localhost:4000/`. This builds the first language only; `bundle exec rake multilingual_serve` builds and serves every language (with `/ja/`).
   - **Optional IIIF level 0 zoom tiles** for large images in `objects/` (requires `vips`):
     ```sh
     bundle exec rake generate_iiif
     ```
   - **Publish on GitHub Pages**:
     1. In `_config.yml`, set `url: https://<your-account>.github.io` and `baseurl: /<your-repo>`.
     2. In your repository's **Settings → Pages**, set **Source** to **GitHub Actions**.
     3. Commit and push to `main`. `.github/workflows/pages.yml` is already included and will build and deploy the site automatically.

---

## Interface Languages

- `_config.yml`: `lang: en` and the list `languages:` (English and Japanese in the demo). Remove `languages:` for a site in one language.
- `_data/locale/<lang>.yml`: the interface text, one file per language. Keys missing from a file fall back to English.
- `_config.ja.yml`, `pages/about.ja.md` and `config_labels` in `_data/locale/ja.yml`: the demo's Japanese title, About page and menu/field labels.
- `bundle exec rake multilingual` builds every language (the GitHub Pages workflow runs it); `bundle exec rake multilingual_serve` previews them on http://localhost:4000/.

## What Is Pre-Installed

This template starts from upstream [CollectionBuilder/collectionbuilder-csv](https://github.com/CollectionBuilder/collectionbuilder-csv) and applies three cb-add-ons plus four setup improvements via [`build-template.zsh`](https://github.com/nakamura196/cb-ja-demo/blob/main/scripts/build-template.zsh):

1. **[cjk-search_cb-add-on](https://github.com/CollectionBuilder/cjk-search_cb-add-on)** (a copy of the [`cjk_index`](https://rubygems.org/gems/cjk_index) gem's Jekyll plugin, in `_plugins/cjk_index/`)
   - Overlapping 2-character (bigram) search index for Chinese, Japanese, and Korean text, built at Jekyll build time from `_data/config-search.csv`.
   - Matches old/new kanji (`圖` / `図`), hiragana/katakana, and Traditional/Simplified Chinese (`圖說` / `图说`) with `variants: [ja, zh-safe]` in `_config.yml`. `zh-safe` keeps Japanese pairs such as `後` / `后` apart; use `zh` for Chinese sites.
   - `pages/search.md` (`layout: search-cjk`) and `pages/browse.md` (`layout: browse-cjk`) are wired up.
2. **[static-iiif_cb-add-on](https://github.com/CollectionBuilder/static-iiif_cb-add-on)** (a copy of the [`static_iiif`](https://github.com/nakamura196/static_iiif) gem, in `_plugins/static_iiif/`)
   - Generates IIIF Presentation 3 manifests (`/iiif/3/<objectid>/manifest.json`) at build time from your metadata CSV for single-image and compound items in `objects/`.
   - Includes the `iiif` item layout (`display_template: iiif`) with Universal Viewer and a Mirador button, plus `bundle exec rake generate_iiif` for static IIIF Image API level 0 tiles. In the demo, `local_chokanzu` (one image) and `local_gunpo09` (nine images) use this layout with manifests made at build time; the other `iiif` items read their manifests from an external IIIF server. Change `display_template` in the CSV to try others.
3. **[museum-theme_cb-add-on](https://github.com/CollectionBuilder/museum-theme_cb-add-on)**
   - A modern look (white and navy, the site name, menu and search on one row), with a light/dark mode toggle (`color-mode-toggle: true`), a Browse/Search grid/list view toggle, and an optional `home-museum` home page layout.
4. **Pre-configured CB-CSV conveniences**
   - `.gitignore` no longer ignores `objects/`, so your local images and generated IIIF tiles can be committed directly.
   - `sass: silence_deprecations: [if-function]` in `_config.yml` keeps the build log clean on Dart Sass.
   - `<meta name="referrer" content="no-referrer">` in development mode (`jekyll s`) avoids 403 errors from external IIIF servers that reject `http://localhost` referrers.
   - `.github/workflows/pages.yml` with commit-SHA-pinned GitHub Actions and `JEKYLL_ENV: production`.

### Copied Files: Fix Them Upstream

Three folders are copies of gems, so they work without the gems in the `Gemfile`. Do not edit them here; send fixes (issue or pull request) to the gem, which is then copied again with its own script (`--check` tells whether a copy matches):

| Copy | Version listed in | Source of truth | Script in the gem |
| --- | --- | --- | --- |
| `_plugins/cjk_index/` | its `README.md` | [cjk_index](https://github.com/nakamura196/cjk_index) | `script/vendor_jekyll.rb` |
| `_plugins/static_iiif/` | its `README.md` | [static_iiif](https://github.com/nakamura196/static_iiif) | `script/vendor_jekyll.rb` |
| theme files listed in `MUSEUM-THEME.md` | `MUSEUM-THEME.md` | [cb-museum-theme](https://github.com/nakamura196/cb-museum-theme) | `script/vendor_copy.rb` |

The language switch in the menu is this template's own `_includes/museum-nav-extra.html`, not part of the copy. The `copies` workflow (`.github/workflows/copies.yml`) checks on every pull request that each copy still matches the version it lists.

---

## Rebuilding from Upstream CB-CSV

This repository started as cb-cjk-template (later renamed to cb-multilingual), which was generated from upstream `CollectionBuilder/collectionbuilder-csv` by [`scripts/build-template.zsh`](https://github.com/nakamura196/cb-ja-demo/blob/main/scripts/build-template.zsh) in `cb-ja-demo`. The interface text is then moved into `_data/locale/` by `_tools/i18n_apply.py`, which can be run again after merging a newer upstream version (it skips text already replaced).

## License

- Template code and add-on files: [MIT License](LICENSE)
- Documentation: [CC BY-SA 4.0](http://creativecommons.org/licenses/by-sa/4.0/)
- Built on [CollectionBuilder-CSV](https://github.com/CollectionBuilder/collectionbuilder-csv) by University of Idaho Library Digital Initiatives and CDIL.
