# Final report: reproduction guide

The final report, *Exploring Trending YouTube Videos*, is available as
[`report/final_report.pdf`](../../report/final_report.pdf), with editable
[Typst source](../../report/final_report.typ). It contains an executive summary,
contents, data preparation and visualization, five applied methods, interpreted
results, limitations, future work, references, and a code-supplement inventory.
Public copies omit student identifiers; submission copies are maintained separately.

## What is included

- `analysis/`: shared R preparation, model fitting, figure export, tests and audits.
- `analysis/output/ppr2/`: full-precision predictions, folds, metrics, tuning choices,
  and run provenance. Checkpoints and temporary logs are excluded.
- `report/figures/` and `report/tables/`: exported assets needed to render the report.
- `data/README.md`: public input source and SHA-256 checksums. Raw inputs are not
  committed; use the downloader before tests or figure regeneration.

The model pipeline retains its `ppr2_*` names; the final report reuses that analysis
rather than claiming an additional model-fitting milestone.

## Requirements

R with its recommended `rpart` package and Typst. The verified versions are
R 4.6.1, rpart 4.1.27, and Typst 0.15.1. An optional pinned Nix development shell
is provided: `nix develop`. No analysis script installs packages automatically.
Historical PPR1 plotting additionally needs the packages declared in `flake.nix`.

Run commands from the repository root.

### Render the committed report (no raw data required)

```sh
typst compile --root . report/final_report.typ report/final_report.pdf
```

### Verify inputs and saved results

```sh
Rscript --vanilla analysis/download_data.R
Rscript --vanilla analysis/tests/test_ppr2.R
Rscript --vanilla analysis/tests/audit_ppr2_outputs.R
```

The downloader checks existing inputs and retrieves them only when missing.
Do not bypass the checksum gate.

### Regenerate figures and tables without refitting

```sh
Rscript --vanilla analysis/final_report_assets.R
typst compile --root . report/final_report.typ report/final_report.pdf
```

The exporter uses shared data preparation and committed model predictions; it
synchronizes assets to the paths referenced by the final report.

### Full model reproduction

```sh
Rscript --vanilla analysis/tests/test_ppr2.R
Rscript --vanilla analysis/ppr2_run.R
Rscript --vanilla analysis/tests/audit_ppr2_outputs.R
Rscript --vanilla analysis/final_report_assets.R
typst compile --root . report/final_report.typ report/final_report.pdf
```

Without local checkpoints, this fits all ten outer folds and the temporal test.
Subsequent runs reuse only checkpoints with matching source/data fingerprints.
After deliberately changing fitting code or data, move/remove only generated
`fold*.rds` checkpoints before refitting; never bypass fingerprint assertions.

## Interpretation contract

- Five methods: OLS, ridge, pruned trees, bagging, and logistic regression.
- OLS/ridge/tree/bagging are compared on log views; logistic is a classification method.
- Engagement rates are separate original-scale ratios, not log responses.
- Main regression metrics pool held-out videos; primary classification AUC averages
  fold AUCs. Pooled curves and average precision summarize different quantities.
- All videos from a channel stay together in each main outer/inner split.
- The temporal test measures a different generalization question and may repeat channels.
- Association estimates are exploratory, adjusted associations, not causal effects.

See [the main README](../../README.md) for headline findings and
[verification notes](VERIFICATION.md) for the report review scope.
