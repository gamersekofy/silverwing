# Exploring Trending YouTube Videos

**Silverwing** is a statistical learning project examining how well video metadata predicts popularity and engagement among videos that appeared on **YouTube Trending in the United States**. Developed for MATH 448 at San Francisco State University, Fall 2026, with Dr. Tao He.

## Report

Read the **[final report (PDF)](report/final_report.pdf)** for the analysis, figures, methods, and limitations. The [Typst source](report/final_report.typ) is included. Earlier progress reports remain in `report/` for context.

## Data and questions

The project uses Kaggle’s [Trending YouTube Video Statistics](https://www.kaggle.com/datasets/datasnaek/youtube-new), covering November 2017–June 2018. Cleaning consolidates 40,949 daily records into **6,348 videos across 2,198 channels**, retaining each video’s last observed trending snapshot.

We study three outcomes: log view counts, high-view classification, and likes/comments per view. Predictors include category, title length, tag count, publication timing, and interaction-disabled flags. Engagement counts and channel identity are excluded from predictors. Metadata are recorded at observation time, not guaranteed to be unchanged since upload.

## Methods and findings

Five methods are applied: **ordinary least squares, ridge regression, pruned decision trees, bagging, and logistic regression**. Regression models are compared on common outcomes; logistic regression addresses the separate classification task.

Evaluation uses 10-fold cross-validation grouped by channel, with five inner grouped folds for tuning. A separate later-period test examines temporal transfer.

| Main log-view model | Held-out RMSE ↓ | R² |
|---|---:|---:|
| Mean-prediction baseline | 1.855 | −0.002 |
| Ordinary least squares | **1.771** | **0.087** |
| Ridge | 1.786 | 0.071 |
| Pruned tree | 1.786 | 0.071 |
| Bagging | 1.801 | 0.055 |

OLS reduced RMSE by approximately **4.5%** relative to the baseline, but most variation remained unexplained. Logistic regression achieved mean fold ROC-AUC **0.673**, with only **5.5% recall** at a 0.5 probability threshold. All models had negative R² on the later-period log-view test. Small performance differences do not establish a decisive winner.

These are associations within an already-trending population—not causal effects, lifetime-view predictions, or a formula for making arbitrary uploads trend. Unequal observation windows and missing channel/content information limit generalization.

## Reproduce the work

Run commands from the repository root. Use **R with the recommended `rpart` package** and **Typst**. The verified environment uses R 4.6.1 and Typst 0.15.1. The pinned `flake.nix` / `flake.lock` provide an optional Nix environment: run `nix develop`, then the commands below. Scripts do not install packages automatically.

**Build the report from committed figures and tables** (no data download or model fitting):

```sh
typst compile --root . report/final_report.typ report/final_report.pdf
```

**Verify data and saved predictions:**

```sh
Rscript --vanilla analysis/download_data.R
Rscript --vanilla analysis/tests/test_ppr2.R
Rscript --vanilla analysis/tests/audit_ppr2_outputs.R
```

Raw data are not committed; the downloader retrieves the public files and checks their SHA-256 hashes. See [data provenance](data/README.md). Auditable predictions, folds, and metrics are committed in `analysis/output/ppr2/`; fitted checkpoints and transient outputs are excluded.

**Refit models and regenerate the report:**

```sh
Rscript --vanilla analysis/ppr2_run.R
Rscript --vanilla analysis/tests/audit_ppr2_outputs.R
Rscript --vanilla analysis/final_report_assets.R
typst compile --root . report/final_report.typ report/final_report.pdf
```

A full refit is substantially slower than rendering the PDF. Checkpoints are reused only when source/data fingerprints match; do not bypass their integrity checks. To regenerate figures from existing saved predictions, run only `final_report_assets.R` before compiling.

## Repository guide

- `analysis/` — shared cleaning, model implementations, validation, and figure exporters. The `ppr2_*` names are retained because the final report builds on that validated pipeline.
- `analysis/tests/` — numerical/preprocessing tests and independent saved-output audit.
- `analysis/output/ppr2/` — portable evaluation results; no fitted checkpoints.
- `report/` — final and progress reports, editable Typst sources, exported figures, and tables.
- `docs/final_report/` — detailed reproduction and verification notes.
- `docs/archive/` and `docs/progRept*/` — historical exploratory work and milestone notes; not additional final methods.
- `data/` — source documentation; raw Kaggle files are downloaded locally.

## Attribution and reuse

Project by **Jannagrace Carandang and Uzair Hamed Mohammed**. Dataset: [datasnaek/youtube-new](https://www.kaggle.com/datasets/datasnaek/youtube-new); consult the upstream listing for its license and attribution requirements. Third-party data are not relicensed by this repository. No software license has been selected for the project code; public visibility alone does not grant an open-source license.
