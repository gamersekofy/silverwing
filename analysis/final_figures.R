# Final-report EDA: exported vector graphics from the shared cleaned video table.
# Run at repository root. No fitting or alteration of existing model results.
source("analysis/data_core.R")
d <- prepare_ppr1_data()$videos
out <- "report/final_figures"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
open <- function(name, w = 7, h = 4) {
  svg(file.path(out, paste0(name, ".svg")), w, h, pointsize = 11)
  par(mar = c(4, 4.5, 2, 1), mgp = c(2.2, .7, 0), las = 1)
}
open("distribution", h = 3.5)
par(mfrow = c(1, 2), mar = c(4, 5.3, 2, .7), mgp = c(3.2, .7, 0))
hist(d$views / 1e6, breaks = 55, col = "grey80", border = "white",
     main = "Raw views", xlab = "Views (millions)")
hist(d$log_views, breaks = 45, col = "grey65", border = "white",
     main = "Natural-log views", xlab = "log(1 + views)")
dev.off()
open("categories", h = 4.8)
par(mar = c(4, 12, 1, 1))
lev <- names(sort(tapply(d$log_views, d$category, median)))
boxplot(log_views ~ factor(category, levels = lev), data = d,
        horizontal = TRUE, outline = FALSE, col = "grey85",
        xlab = "log(1 + views)", ylab = "", cex.axis = .85)
dev.off()
open("metadata", h = 3.5)
par(mfrow = c(1, 2), mar = c(4, 4.2, 2, .7))
for (v in c("title_length", "tag_count")) {
  plot(d[[v]], d$log_views, pch = 16, cex = .3,
       col = adjustcolor("black", .12), ylab = "log(1 + views)",
       xlab = if (v == "title_length") "Title characters" else "Tag count")
  abline(lm(d$log_views ~ d[[v]]), lwd = 2)
}
dev.off()
open("engagement", h = 4)
par(mfrow = c(1, 2), mar = c(4, 4.4, 2, .8))
for (v in c("like_rate", "comment_rate")) {
  # The plotted domain is trimmed only for readability; models retain all values.
  cap <- unname(quantile(d[[v]], .99))
  hist(100 * d[[v]][d[[v]] <= cap], breaks = 40, col = "grey75",
       border = "white", xlab = "Interactions per 100 views",
       main = if (v == "like_rate") "Like rate" else "Comment rate")
}
dev.off()
vars <- c("views", "title_length", "title_word_count", "tag_count",
          "like_rate", "comment_rate")
stats <- t(sapply(d[vars], function(x)
  c(Min = min(x), Q1 = quantile(x, .25), Median = median(x),
    Mean = mean(x), Q3 = quantile(x, .75), Max = max(x))))
write.csv(stats, file.path(out, "descriptive.csv"))
cat("Video count:", nrow(d), "\n")
print(stats)
print(sort(table(d$category), decreasing = TRUE))
cat("Missing model fields:", sum(is.na(d[, vars])), "\n")
cat("Raw missing fields:\n")
print(colSums(is.na(read_trending_raw())))
cat("Period:", as.character(range(d$trending_date_parsed)), "\n")
