# Data

Raw input for this project is the Kaggle **"Trending YouTube Video Statistics"**
dataset: daily snapshots of the videos that appeared on YouTube's Trending tab, for
several regions, plus a per-region category-id lookup.

The raw files are **not tracked in git** (see `.gitignore`). This README records
what to download and how to verify it, so the project stays reproducible without
redistributing third-party raw data. Only the two US input files are required.

## Files used by the analysis

| File | Bytes | SHA-256 |
|---|---:|---|
| `USvideos.csv` | 62,756,152 | `09b4eb71295752705e472ebefeac9d2afab4177b7a818af795dea62744a48eb2` |
| `US_category_id.json` | 8,496 | `2e892c5a5e48d284e40fd37de0313912264041aef8833e5323bd2b2fd08c7e25` |

Only the **US** files are read by the current code (`analysis/*.R`). Other regional files are not needed for this analysis.

## How to obtain

Preferred: run the fetcher, which downloads the archive, extracts its regional CSV/JSON files into this folder, and
verifies the checksums:

```sh
Rscript analysis/download_data.R            # fetch if missing
Rscript analysis/download_data.R --force    # re-download
Rscript analysis/download_data.R --from-zip ~/Downloads/youtube-new.zip
```

It uses public HTTPS and reads no Kaggle credentials. SHA-256 verification uses the
R package `digest` when present, otherwise `sha256sum` or `shasum`.

Equivalent manual alternatives: `kagglehub.dataset_download("datasnaek/youtube-new")`, or
`curl -L -o youtube-new.zip https://www.kaggle.com/api/v1/datasets/download/datasnaek/youtube-new`
followed by unzipping the `*videos.csv` / `*_category_id.json` files flat into `data/`.

## Attribution

The canonical source for the files and checksums above is the
[`datasnaek/youtube-new`](https://www.kaggle.com/datasets/datasnaek/youtube-new)
release. Early proposal wording used a different attribution; the final report
uses this dataset listing. Refer to the upstream listing for data licensing and
citation terms; this repository does not grant rights to third-party data.

## Verify integrity

```sh
sha256sum data/USvideos.csv data/US_category_id.json
```

Expected digests are in the table above. If a digest does not match, re-download.

## Notes for anyone running the code

- `trending_date` uses the format `YY.DD.MM` (e.g. `17.14.11` = 2017-11-14) — **not**
  `YY.MM.DD`.
- `publish_time` is UTC.
- In `tags`, the literal string `[none]` means "no tags" (count as 0).
