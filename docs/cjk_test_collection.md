# CJK test collection

`_data/cjk-test-metadata.csv` is a small collection for trying the template and
CJK search with Chinese, Japanese and Korean material. It has 30 items
(plus 9 child images of one compound object), all from the University of Tokyo
Digital Archives.

| Group | Items | Language | What it tests |
|---|---|---|---|
| Veritable Records of the Joseon Dynasty | 6 | Classical Chinese (`lzh`) | Titles use Japanese simplified forms (実録); a search for the traditional forms 實錄 should find them |
| Ogura Collection | 12 | Korean (`kor`) | Hangul, Chinese characters and Hangul readings (in `alternative`) |
| Agricultural and Life Sciences Library | 12 | Japanese (`jpn`) | Old and new forms side by side (圖 / 図, 寫 / 冩), maps with coordinates, IIIF from elsewhere, and two items whose images are served from this site (one a compound object) |

`title` and `description` are in English. The original text is in
`title_original`, `alternative` and `description_original`, which are indexed
for search.

## Use it

The template's demo uses this collection: `_config.yml` has
`metadata: cjk-test-metadata`, and `featured-image` in `_data/theme.yml` is an
item in it (`agri_627f6b5d`). Build as usual (`rake multilingual`, or
`rake multilingual_serve`).

To build the CollectionBuilder-CSV demo (University of Idaho) instead, set
`metadata: demo-compoundobjects-metadata` and `featured-image: demo_033`.

Most items load their images from the University of Tokyo IIIF server, so the
viewer can take a few seconds to show the first image.

## Things to know

- Some Ogura titles contain characters for archaic Hangul (such as arae-a)
  encoded in the Unicode Private Use Area, as in the source data. They show as
  boxes in most fonts and cannot be found by search. This is left as it is, as
  an example of data you may meet.
- The English titles and descriptions were written for this collection from
  the Japanese records. Romanized Korean titles follow Revised Romanization.

## Rights

- Veritable Records (`jitsu_*`): General Library, The University of Tokyo.
  Free to reuse without application:
  https://www.lib.u-tokyo.ac.jp/ja/library/general/reuse
- All other items: CC BY 4.0. Credit the holding institution in `holding`:
  https://www.lib.u-tokyo.ac.jp/ja/library/contents/archives-top/reuse
