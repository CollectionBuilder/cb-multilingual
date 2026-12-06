---
# Japanese version of pages/about.md for the multilingual build (see docs/localization.md).
# Same permalink, lang: ja. The rest of the front matter (layout, featured image,
# credits, ...) comes from about.md; only the keys set here change.
title: このサイトについて
lang: ja
permalink: /about.html
heading: コレクションについて
---

## このサイトについて

これは [CollectionBuilder-CSV](https://github.com/CollectionBuilder/collectionbuilder-csv) のデモのコレクションです。アイダホ大学図書館の[デジタルコレクション](https://www.lib.uidaho.edu/digital/)と、[東京大学デジタルアーカイブポータル](https://da.dl.itc.u-tokyo.ac.jp/)の資料を収めています。
画面の文言は `_data/locale/ja.yml` から、このページの本文は `pages/about.ja.md` から読んでいます。
資料の題名や解説は、メタデータの CSV に書いたとおりに表示されます。

{% include feature/button.html text="資料の一覧を見る" link="/browse.html" color="primary" %}
