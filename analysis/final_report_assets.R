# Assemble the final-report figures and tables from the shared raw data and
# saved modeling predictions. Run from the extracted supplement's root.
# This does not refit models; ppr2_run.R owns model fitting and validation.
source("analysis/final_figures.R")
source("analysis/ppr2_present.R")
dir.create("report/figures", recursive = TRUE, showWarnings = FALSE)
dir.create("report/tables", recursive = TRUE, showWarnings = FALSE)
copy_group <- function(from, to, pattern) {
  paths <- list.files(from, pattern = pattern, full.names = TRUE)
  stopifnot(length(paths) > 0L, all(file.copy(paths, to, overwrite = TRUE)))
}
copy_group("report/final_figures", "report/figures", "\\.svg$")
copy_group("report/figures/ppr2", "report/figures", "\\.svg$")
copy_group("report/ppr2_tables", "report/tables", "\\.csv$")
cat("Final report assets synchronized; compile report/final_report.typ.\n")
