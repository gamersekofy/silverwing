# Final-report verification

## Requirements covered
- Title page: project title, authors in requested order, term.
  Instructor: Dr. Tao He. Public report copies omit student identifiers.
- First content page: abstract / executive summary.
- Contents: generated and linked by Typst.
- Body: introduction; data provenance, ordered cleaning and missingness;
  exported EDA figures; five described/applied course methods; evaluation;
  numerical results with tables/graphs; limitations; conclusion and future work.
- Separate code supplement: R analysis scripts and tests, with portable README.
- GitHub source link included in the body and references.
- No R/Python commands or terminal-output screenshots in the report.
- Plain Typst built-ins: no imported theme, custom fonts, colors, or margins.
  Cover title is locally enlarged to 16 pt; other text retains default sizing.

## Reference review
Extracted text from all four supplied PDFs. Visually inspected the rubric,
representative abstract and methods/results pages from both instructor samples,
and presentation material including the methods and secondary-results slides.
Samples informed structure, not copied analysis or methodological assumptions.

## Executed checks
- Submission cover reviewed separately; identifiers are omitted from public repository copies.
- Rebuilt PDF with Typst 0.15.1; 23 A4 pages (cover plus 22 numbered pages).
- Standalone source archive re-extracted and recompiled independently; extracted text is identical across all 23 pages.
- Archived `test_ppr2.R` and `audit_ppr2_outputs.R` both passed; archived data files verified.
- Shared raw-data preparation and final EDA exporter executed.
- Both supplied public input checksums passed the original downloader gate.
- test_ppr2.R passed in the project environment and again in the standalone package.
- audit_ppr2_outputs.R passed in both locations.
- Standalone final_report_assets.R regenerated EDA plots, model plots and tables.
- Typst 0.15.1 compiled without document warnings.
- Every report page visually inspected; final changed pages reinspected.
- Checked formulas, plot labels/captions, table widths, and live contents.
- Final PDF: 23 A4 pages, comprising cover plus 22 numbered pages.

## Scope and limitations
Existing model predictions were independently checked and reused; no fresh full
model refit is claimed for this writing revision. A reproducibility path to refit
all ten outer folds and the temporal comparison is supplied. No Git publication
or submission occurred. Historical reports remain untouched.

## Public repository preparation

- Added a concise project overview, result summary, repository map, and executable reproduction commands.
- Preserved exported report assets and portable evaluation CSVs; raw data and fitted checkpoints remain excluded.
- Archived the early root exploratory draft under `docs/archive/` and replaced its machine-specific input path.
- Unit/preprocessing tests and the independent saved-output audit passed during release preparation.
- The final-report writing revision reused existing predictions; no fresh full refit is claimed.
