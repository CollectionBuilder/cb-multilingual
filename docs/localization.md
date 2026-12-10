# Interface language

Every word the templates print around your collection (button labels, headings,
placeholders, screen-reader text) comes from one file per language in
`_data/locale/`. English (`en.yml`), Japanese (`ja.yml`), Simplified Chinese
(`zh-Hans.yml`), Traditional Chinese (`zh-Hant.yml`), Korean (`ko.yml`), Spanish
(`es.yml`) and German (`de.yml`) are included.

## Use another language

Set `lang` in `_config.yml`:

```yaml
lang: ja
```

This sets `<html lang="ja">` and reads the interface text from `_data/locale/ja.yml`.
Any key missing from that file falls back to the English text written in the
template, so a partial translation never breaks a page.

Text that belongs to your collection is not in these files. Translate it where it lives:

- navigation labels: `_data/config-nav.csv`
- metadata field names: `_data/config-metadata.csv`, `config-browse.csv`, `config-search.csv`, ...
- page titles and page text: the files in `pages/`
- item metadata: your metadata CSV

## Add a language

1. Copy `_data/locale/en.yml` to `_data/locale/<lang>.yml` (for example `fr.yml`).
2. Translate the values on the right of each colon. Do not change the keys.
   Keep the placeholders `%n`, `%total`, `%s`, `%e` and any HTML tags.
3. Set `lang: <lang>` in `_config.yml` and build.

To share the translation, open a pull request that adds the one new file.

## Build the site in several languages

One repository can publish the same collection in more than one interface
language: one build per language, each with a language switch in the menu bar.

1. List the languages in `_config.yml`. The first one is built at the site's
   root, the others at `/<code>/` (for example `/ja/`):

   ```yaml
   lang: en
   languages:
     - code: en
       label: English
     - code: ja
       label: 日本語
   ```

   `label` is the language's name in that language: the switch in the menu bar
   (`_includes/lang-switch.html`) shows the current one beside a globe icon and
   lists all of them in a dropdown, so the bar keeps one row however many
   languages you add. It keeps the search query and the browse filter when the
   reader switches.

2. Build them all:

   ```sh
   bundle exec rake multilingual          # into _site/ and _site/ja/
   bundle exec rake multilingual_serve    # the same, served on http://localhost:4000/
   ```

   `bundle exec jekyll build` and `jekyll serve` still work, but build only the
   first language. The GitHub Pages workflow (`.github/workflows/pages.yml`) runs
   `rake multilingual`. Without `languages:` that task is a plain `jekyll build`.

3. Optional, per language:
   - `_config.<code>.yml`: settings that differ in that language, such as `title`,
     `tagline` and `description`. Keep only the keys that differ.
   - `config_labels` in `_data/locale/<code>.yml`: the labels from your
     `_data/config-*.csv` files (menu items, metadata field names, browse and
     table labels), keyed by the CSV's `field` column (`stub` for `config-nav`):

     ```yaml
     config_labels:
       config-nav:
         /browse.html: 一覧
       config-metadata:
         title: 題名
       config-browse:
         date: { display_name: 日付, sort_name: 作成日 }
     ```

   - Page text: next to `pages/about.md`, add `pages/about.ja.md` with
     `lang: ja`, the same `permalink`, and the translated title and text. It
     replaces the page in the Japanese build and inherits the rest of the front
     matter (layout and options) from `about.md`.

Item metadata (titles, descriptions) is shown as it is in the metadata CSV in
every language.

The other language builds do not keep a copy of `objects/` (images and IIIF
files) or `assets/lib/`: their pages use the first build's, so each file is
published once. Static IIIF manifests are written by the first build only.

How it works: `_plugins/cb_multilingual.rb` (language links, page variants and
config labels), `rakelib/multilingual.rake` (the builds), `_includes/lang-switch.html`
(the switch, placed in the menu by `_includes/museum-nav-extra.html`) and `hreflang` links in `_includes/head/head.html`.

## Status of the included translations

- `ja.yml`: all keys.
- `zh-Hans.yml`, `zh-Hant.yml`, `ko.yml`: all keys, including `config_labels` for
  the demo data. `zh-Hant.yml` follows usage in Taiwan (詮釋資料 for metadata).
  Corrections from native speakers are welcome.
- `es.yml`, `de.yml`: all keys of `en.yml`, plus `template_labels` and `datatables`.
  The first part was moved from [CB-Translate](https://github.com/CollectionBuilder/cb-translate)
  with `_tools/migrate_cb_translate.py`; the rest was added in December 2026 and has
  not yet been reviewed by a native speaker. Corrections are welcome.
  `config_labels` (the demo's navigation and field names) is not translated yet.

## For template editors

Each template that prints interface text starts with

```liquid
{%- assign t = site.data.locale[site.lang] -%}
```

and each string is written as `{{ t.key | default: "English text" }}`.
When you add new text to a template, add the key to `en.yml` too.

`_tools/i18n_apply.py` rewrites the stock CollectionBuilder-CSV templates into this
form. It is idempotent, so it can be run again after merging a new upstream version.
