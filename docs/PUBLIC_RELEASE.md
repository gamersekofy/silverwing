# Public release checklist

## Current tree

The final report PDF, Typst source, exported figures/tables, and portable evaluation
results are committed. Raw inputs, fitted checkpoints, local review renders, and
machine-specific logs are excluded. The public report copies and proposal omit
student identifiers. Submission copies are maintained separately.

Checks performed during preparation:

- Numerical/preprocessing tests and independent prediction audits passed.
- Raw US input checksums passed.
- Final figure/table regeneration completed successfully.
- A clean export of tracked files compiled the final report to 23 A4 pages;
  extracted text matched the public PDF, and the saved-output audit passed without
  raw inputs or fitted checkpoints.
- Local Markdown links resolved; credential-pattern and machine-path scans found
  no matches in the release files. These bounded checks are not a comprehensive
  security audit.

## Publication blocker: historical identifiers

A separate privacy review found student identifiers in two older reachable commits,
including historical versions of `docs/proposal.txt` and the first two report
sources/PDFs. Removing identifiers from the current tree does not remove them from
Git history. **Do not publish the existing history until it is sanitized.**

No history rewrite or push has been performed. Rewriting shared history needs
explicit approval and coordination with collaborators. A clean snapshot in a new
public repository is another option; it does not remove information from any
previously published repository or copies. Neither option is executed by this
checklist. Recheck all branches/tags intended for publication afterward.

## Licensing

No software license has been selected. Choose one with the collaborators if broad
code reuse is intended. Data licensing remains governed by the upstream Kaggle
listing, independently of any license selected for this repository.
