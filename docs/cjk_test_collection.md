# CJK test collection

The demo metadata, `_data/demo-multilingual-metadata.csv`, has two parts:
the CollectionBuilder-CSV demo items from the University of Idaho (`demo_*`,
`comp*`), which cover every item layout, and 11 items from the University of
Tokyo Digital Archives for trying the template and CJK search with Chinese,
Japanese and Korean material. This page is about the CJK items. They are the
fewest that cover each case below.

| Item | Language | What it tests |
|---|---|---|
| `jitsu_8edec05c` | Classical Chinese (`lzh`) | The title uses the Japanese simplified form 実録; a search for the traditional 實錄 should find it |
| `ogura_5f1ba74f` | Korean (`kor`) | Hangul with Chinese characters (소학언초[小學諺抄]); searches 小学 and 소학 on the home page |
| `ogura_83a81497` | Korean (`kor`) | Chinese characters only (中庸諺解); search 中庸 on the home page |
| `ogura_4e4d1e44` | Korean (`kor`) | Archaic Hangul in the Private Use Area (see below) |
| `agri_f9dbea50`, `agri_2c310bb0` | Japanese (`jpn`) | Old and new forms (圖譜 / 図譜); search 図譜 on the home page should find both |
| `agri_b4814f58` | Japanese (`jpn`) | A variant form (冩 for 寫) |
| `agri_627f6b5d` | Japanese (`jpn`) | The banner image on the home page (`featured-image` in `_data/theme.yml`) |
| `agri_6d032fb5` | Japanese (`jpn`) | Coordinates (map), images from another IIIF server |
| `local_chokanzu` | Japanese (`jpn`) | Images served from this site (`objects/`), with a manifest made at build time; coordinates |
| `local_gunpo09` | Japanese (`jpn`) | The same with three child images (`local_gunpo09_01`–`03`) |

`title` and `description` are in English. The original text is in
`title_original`, `alternative` and `description_original`, which are indexed
for search.

`date` holds a year or an ISO date (`1895-08`, `1922`), so that the home page's
Time Span and the timeline can read it. The date as written in the source
catalogue (`1895年8月刊`, `[大正11(1922)]`, `[書写年不明]`) is kept in
`date_original` and shown on the item page.

## Use it

The template's demo uses this file: `_config.yml` has
`metadata: demo-multilingual-metadata`. Build as usual (`rake multilingual`, or
`rake multilingual_serve`).

To build only the CollectionBuilder-CSV demo (University of Idaho), set
`metadata: demo-compoundobjects-metadata` and `featured-image: demo_033`.

Most CJK items load their images from the University of Tokyo IIIF server, so
the viewer can take a few seconds to show the first image.

## Things to know

- One Ogura title (`ogura_4e4d1e44`) contains characters for archaic Hangul (such as arae-a)
  encoded in the Unicode Private Use Area, as in the source data. They show as
  boxes in most fonts and cannot be found by search. This is left as it is, as
  an example of data you may meet.
- The English titles and descriptions were written for this collection from
  the Japanese records. Romanized Korean titles follow Revised Romanization.

## Rights

- Veritable Records (`jitsu_8edec05c`): General Library, The University of Tokyo.
  Free to reuse without application:
  https://www.lib.u-tokyo.ac.jp/ja/library/general/reuse
- All other CJK items: CC BY 4.0. Credit the holding institution in `holding`:
  https://www.lib.u-tokyo.ac.jp/ja/library/contents/archives-top/reuse
