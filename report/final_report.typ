#import "ppr2_numbers.typ": results
#let tab(path, cols) = {
  let rows = csv("tables/" + path)
  let headers = ("R2": $R^2$, "Fold_SD": [Fold RMSE SD], "Mean_AUC": [Mean AUC], "CI95": [95% CI], "p": [_p_], "RMSE_pp": [RMSE (pp)], "MAE_pp": [MAE (pp)], "Raw_MAE": [MAE (views)], "Raw_RMSE": [RMSE (views)], "CV_RMSE": [CV RMSE], "Time_RMSE": [Time RMSE], "Time_MAE": [Time MAE], "Time_R2": [Time #math.equation(block: false, $R^2$)])
  table(columns: cols, table.header(..rows.first().map(x => strong(headers.at(x, default: x)))),
    ..rows.slice(1).flatten())
}
#let plot(path, caption) = figure(image("figures/" + path, width: 100%), caption: caption)

#align(center)[
  #v(2cm)
  #text(size: 16pt, weight: "bold")[Exploring Trending YouTube Videos]

  Final Project Report

  MATH 448: Introduction to Statistical Learning and Data Mining

  San Francisco State University

  Instructor: Dr. Tao He

  #v(1.5cm)
  Jannagrace Carandang

  #v(.5cm)
  Uzair Hamed Mohammed

  #v(1.5cm)
  Fall 2026
]
#pagebreak()
#set page(numbering: "1")
#counter(page).update(1)
#set heading(numbering: "1.1")

= Executive Summary
This study examines how well video metadata predicts popularity and engagement among videos already observed on the United States YouTube Trending list. The source is Kaggle’s _Trending YouTube Video Statistics_ dataset. Its 40,949 daily records were reorganized into 6,348 distinct videos from 2,198 channels, retaining each video’s last available trending snapshot. Eight metadata attributes were represented by 27 numerical predictors in each outer training fold. The primary outcome was the natural logarithm of one plus views; secondary outcomes were high-view classification and likes and comments per view.

Five statistical learning methods were implemented: ordinary least squares regression, ridge regression, pruned decision trees, bootstrap aggregation (bagging), and logistic regression. Regression methods were compared on the same log-view outcome; logistic regression addressed the separate classification question. Evaluation used ten outer folds grouped by channel, with five inner channel-grouped folds for ridge and tree tuning. Feature transformations and high-view thresholds were learned from training data only. A separate later-period test assessed temporal transfer.

Ordinary least squares had the lowest observed log-view root mean squared error (RMSE), #results.best_rmse, versus #results.baseline_rmse for a training-mean baseline, a #results.improvement% reduction. Its held-out coefficient of determination was #results.best_r2. Ridge, pruned trees, and bagging did not improve the main comparison. Logistic regression had the highest mean fold ROC-AUC, #results.best_auc, but detected only #results.logistic_recall% of high-view videos at the fixed 0.5 probability threshold. Linear regression explained more variation in like rate than comment rate, with held-out coefficients of determination of #results.like_r2 and #results.comment_r2, respectively. All log-view methods had negative coefficients of determination in later-period testing.

The results indicate limited predictive signal in this metadata representation, not a reliable formula for YouTube success. Associations with title length and tags do not establish causal effects, and findings do not describe the probability that an arbitrary upload will trend. Future work should prioritize comparable observation windows, channel-size and content information, newer data, and evaluation aligned with the intended deployment setting.

#pagebreak()
#outline(title: [Table of Contents], depth: 2)
#pagebreak()

= Introduction
Popularity on an online video platform can mean several different things. View count describes reach, whereas likes and comments relative to views describe interaction conditional on that reach. A video may attract a large audience without a correspondingly high interaction rate. Separating these outcomes is therefore necessary when asking whether metadata provides useful information about video performance.

Silverwing investigates three questions. First, how accurately can metadata predict last-observed views among U.S. trending videos? Second, can that information distinguish relatively high-view videos from the remaining videos? Third, how much variation in likes and comments per view can the same metadata explain? A related inferential objective is to describe adjusted associations between metadata and log views, while distinguishing statistical evidence from predictive usefulness.

The dataset offers a setting for comparing simple linear models with regularized and nonlinear alternatives, using the statistical learning framework in [2]. Category differences, title length, tag count, and publication timing might have additive effects, threshold effects, or interactions. Ordinary least squares provides an interpretable starting point; ridge constrains coefficient magnitudes; decision trees permit recursive rules; and bagging averages many trees. Logistic regression supplies a fifth method for the binary high-view task. These choices compare different modeling strategies without treating the number of algorithms as a substitute for appropriate evaluation.

The target population must be stated narrowly. Every included video was observed on Trending. There is no comparison group of uploads that never trended, so the study cannot estimate the probability of entering Trending or identify what causes a new upload to become viral. Moreover, view counts were recorded at unequal ages. The primary response is a last-observed snapshot, not eventual lifetime views and not views after a common number of days.

The report combines the preparation and exploratory work established in the first milestone with the validation and modeling developed in the second milestone. The final synthesis follows the presentation’s sequence while expanding the data definitions, evaluation design, five implemented methods, and interpretation of negative results. Lasso, random forests, boosting, and support vector machines are not claimed as completed analyses.

The project’s code is available on GitHub at
#link("https://github.com/gamersekofy/silverwing").
The accompanying supplement supplies the exact R scripts and report assets used for this report.

#pagebreak()
= Data Description, Cleaning, and Reorganization
== Source and observational unit
The public source is the U.S. subset of _Trending YouTube Video Statistics_ [1], comprising a daily snapshot file and its category-label lookup. Trending dates span November 14, 2017, through June 14, 2018. The original file contains 40,949 rows, 16 raw fields, and 6,351 distinct video identifiers. Repeated appearances of the same video on successive days are expected: a daily row is not a new video.

The 16 raw fields cover video identifier, trending date, title, channel title, category identifier, publication timestamp, tags, views, likes, dislikes, comment count, thumbnail link, comments-disabled status, ratings-disabled status, unavailable/removed status, and description. Derived title metrics and publication weekday are constructed variables, not additional original fields. Channel title is used to define evaluation groups, but neither channel identity nor video identity enters the predictor matrix.

== Ordered cleaning
The same preparation implementation is shared across the exploratory and modeling stages. Applying the steps in a fixed order makes the row counts auditable.

#figure(
  table(columns: (3fr, 1fr, 2fr),
    table.header([*Stage*], [*Rows retained*], [*Change*]),
    [Original daily records], [40,949], [Daily snapshots],
    [Remove unavailable/removed records], [40,926], [23 removed],
    [Remove exact duplicate records], [40,878], [48 removed],
    [Keep last record per video and trending day], [40,876], [2 removed],
    [Keep last trending snapshot per video], [6,348], [Distinct videos],
  ),
  caption: [Ordered preparation counts. The final reduction consolidates repeated observations; it is not the removal of 34,528 invalid videos.]
)

Unavailable or removed records were excluded before deduplication. Exact repeated records were removed next. When more than one record remained for a video on the same trending date, the last file occurrence was retained. Records were then ordered by video and trending date, and each video’s final observed snapshot was selected. This avoids treating a repeatedly trending video as multiple independent cases and prevents frequent appearances from automatically receiving greater weight.

The resulting modeling table contains 6,348 videos across 2,198 channel-title groups and 16 observed categories. Because groups are based on recorded channel titles rather than verified immutable channel identifiers, renaming or identical titles remain possible measurement limitations.

== Missingness and validity checks
The raw description field contains 570 missing entries; descriptions are not modeled, so these entries do not require imputation or deletion. The other raw fields have no missing values under the project importer. Missing, empty, or “[none]” tag strings are explicitly treated as zero tags; this records absence rather than substituting an average tag count. All final modeled values and outcomes are complete and finite, category codes resolve to labels, and every retained video has positive views. Consequently, rate denominators are nonzero and no modeled row is removed through a complete-case filter.

#pagebreak()
== Outcomes and predictor representation
The primary regression outcome is $y_i = ln(1 + v_i)$, where $v_i$ is the view count at the retained snapshot. The addition of one makes the transformation defined at zero, although all retained counts are positive. Likes per view and comments per view are modeled separately on their original ratio scales. High-view classification uses a threshold estimated from the relevant training data, rather than a single label created from the entire dataset.

#figure(
  table(columns: (2.1fr, 3.4fr, 1fr),
    table.header([*Attribute*], [*Representation*], [*Columns*]),
    [Category], [Indicators; training-rare categories pooled], [14],
    [Publication weekday], [Six indicators for seven weekdays], [6],
    [Title characters], [Unicode character count], [1],
    [Title words], [Unicode-whitespace word count], [1],
    [Tag count], [Number of pipe-separated tags], [1],
    [Publication hour], [Sine and cosine of UTC hour], [2],
    [Comments disabled], [Binary indicator], [1],
    [Ratings disabled], [Binary indicator], [1],
    [*Total*], [*Eight underlying attributes*], [*27*],
  ),
  caption: [Predictor representation in every outer training fold, excluding the intercept. Category membership and nonconstant columns are relearned inside training partitions.]
)

Publication timestamps are parsed in coordinated universal time. Weekday runs from Monday through Sunday. Hour is represented cyclically by $sin(2 pi h / 24)$ and $cos(2 pi h / 24)$ so adjacent hours around midnight are not artificially far apart. Categories occurring fewer than 20 times in a training partition are mapped to “Other”; unseen validation categories receive the same mapping. Fourteen category columns and six weekday columns arise from reference-level coding. Constant columns are removed using training data, and all retained columns are centered and standardized using training means and sample standard deviations.

Likes, dislikes, comment counts, their logarithms, and all engagement ratios are excluded from predictors. The lag between publication and trending is also excluded. These decisions avoid directly supplying outcome-related activity or a quantity requiring observation of the trending event. Channel identity is reserved for grouping, not memorization.

These are metadata recorded with the selected snapshot. Titles, tags, and disabled-interaction settings are not certified to equal their original upload-time values. Accordingly, the analysis should not be described as a fully validated upload-time forecasting system.

#pagebreak()
= Exploratory Data Visualization
== Raw and transformed view distributions
Views are highly heterogeneous. The median is approximately 516,215, whereas the mean is approximately 1,962,282. Counts range from 559 to 225,211,923. The middle half lies between about 159,053 and 1,473,578 views. Thus, a small set of extremely popular videos strongly influences the arithmetic mean.

#plot("distribution.svg", [View counts before and after the natural-log transformation. Both panels use all 6,348 videos; no extreme videos were deleted.])

On the raw scale, most videos occupy the lowest bins and a long tail extends to hundreds of millions of views. On the log scale, the distribution is substantially more symmetric. The previously reported skewness decreases from approximately 14.2 to −0.46. The purpose is not to manufacture a normal response, but to keep proportional differences meaningful and reduce domination of squared error by a few huge counts. A bell-shaped response is not itself an assumption required for least-squares prediction, nor does this figure justify automatically transforming every other outcome.

The typical title contains 48 characters and eight words; median tag count is 19, with an interquartile range of 10–29. These summaries indicate substantial variation in the proposed metadata, but do not by themselves establish predictive relationships.

== Engagement distributions
#plot("engagement.svg", [Like and comment rates, expressed as interactions per 100 views. Each panel displays values through that outcome’s 99th percentile for readability only. All observations remain in the rate-model evaluation.])

The median like rate is 2.41%, compared with a mean of 2.97%. The median comment rate is 0.266%, compared with a mean of 0.405%. Both distributions are right-skewed. Disabled interactions create structural zeros, which remain part of the descriptive and predictive task. These rates are observed ratios, not guaranteed measures of sentiment or content quality.

#pagebreak()
== Category differences and noisy metadata associations
#plot("categories.svg", [Log views by category, ordered by sample median. Boxes show the interquartile range; individual outlier symbols are suppressed only to make the comparison readable.])

Category medians differ, with Gaming and Music near the upper end and Nonprofits & Activism near the lower end. Nevertheless, broad and overlapping boxes indicate considerable variation within categories. The groups are also unequal: Entertainment contains 1,619 videos, Music 801, Nonprofits & Activism 14, and Shows only four. A median based on a tiny category is particularly uncertain. Category differences are descriptive, not proof of a causal effect of choosing a category.

#plot("metadata.svg", [Title characters and tag count against log views. Straight lines are descriptive univariate fits, not the multivariable prediction model.])

The univariate title-character relationship is mildly negative and the tag-count relationship mildly positive. The large vertical spread matters more than the shallow slopes: neither feature precisely predicts an individual video’s outcome. Thresholds or interactions remain plausible, motivating tree-based comparisons, but the scatterplots do not establish that the true relationship must be nonlinear. Engagement per view is likewise distinct from reach; high-view categories need not have the largest like or comment ratios.

#pagebreak()
= Methodology and Evaluation Design
== Channel-grouped nested cross-validation
The primary comparison uses ten outer folds, generated with seed 20261111. Allocation balances video counts using channel-group sizes without looking at outcomes. All videos sharing a channel-title group remain in one fold. Outer test folds contain 634 or 635 videos; the remaining 5,714 or 5,713 videos form the corresponding training sets. Each video therefore receives exactly one out-of-fold prediction from each applicable method.

Grouping addresses dependence and prevents a model from benefiting from the same channel’s presence on both sides of a primary train/test split. It evaluates transfer to held-out channel groups within this historical trending-video sample. It is not equivalent to random row splitting, temporal validation, or testing new uploads from familiar channels. Errors are pooled with equal weight per video, so prolific channels still contribute more observations to the aggregate than channels with few videos.

Within each outer training set, five inner channel-grouped folds select ridge penalties and tree pruning levels. Category pooling, centering, scaling, and column selection are learned anew from each inner training partition. Final outer models then relearn those transformations on the full outer training set. Outer held-out outcomes are not used for tuning or preprocessing.

The one-standard-error rule chooses the strongest penalty or pruning level whose mean inner validation loss is within one estimated standard error of the smallest mean loss. This deliberately favors simpler eligible models. Regression tuning uses mean squared error; classification-tree tuning uses Brier loss. The calculation is a model-selection heuristic, not a formal confidence interval for performance.

== Outcomes and baselines
For classification, a video is positive when its views are at least the training sample’s 75th percentile. Both training and validation labels use that training threshold. Inner tuning repeats this definition inside each inner split. Outer thresholds range from 1,431,462 to 1,514,355 views; pooled outer positive prevalence is 25.1%. The decision probability threshold is fixed at 0.5 rather than optimized on held-out data.

Regression baselines predict the relevant training outcome’s mean. The classification baseline assigns the training positive proportion to every test video; at a 0.5 cutoff, this predicts the majority class for all videos. Baselines establish whether a fitted model improves upon having no metadata, not whether it meets an operational accuracy standard.

== Scope of the five methods
Ordinary least squares, ridge, pruned trees, and bagging are compared on log views. Ordinary least squares, ridge, and pruned trees also model the two engagement rates. Logistic regression, a classification tree, and classification bagging address high-view status. Bagging is not evaluated for the rate outcomes, and logistic regression is not treated as a continuous view-count model. The five distinct methods are described below; the constant baselines are not counted toward that total.

#pagebreak()
== Ordinary least squares regression
Ordinary least squares (OLS) estimates an additive linear relationship between standardized predictors and the response:
$ hat(y)_i = hat(beta)_0 + sum_(j=1)^p x_(i j) hat(beta)_j. $
Coefficients minimize the sum of squared training residuals. The intercept is included. Category and weekday indicators allow level-specific differences, but no pairwise interactions or nonlinear basis terms beyond the cyclic hour encoding are added.

OLS provides an interpretable benchmark with no model-specific tuning parameter. Its limitations include restrictive functional form and possible sensitivity to correlated predictors, such as title characters and word count. A statistically detectable coefficient need not produce a large reduction in held-out prediction error. The secondary full-data association fit is kept separate from out-of-fold performance assessment.

== Ridge regression
Ridge retains the same additive linear predictor but discourages large slopes. The implemented objective is
$ frac(1, n) sum_(i=1)^n (y_i - beta_0 - sum_(j=1)^p x_(i j) beta_j)^2
  + lambda sum_(j=1)^p beta_j^2. $
The intercept is not penalized. Standardization uses training-only sample standard deviations. This explicit mean-squared-loss normalization matters: a value of $lambda$ cannot be compared directly with software using a different scaling convention.

Thirteen candidate penalties, from $10^(-4)$ through $10^2$ on a logarithmic grid, are examined by inner grouped validation. The one-standard-error rule chooses the strongest eligible penalty separately for each response. Ridge can stabilize correlated coefficient estimates by trading variance for bias; unlike lasso, it does not ordinarily force slopes exactly to zero. Whether that tradeoff improves prediction is an empirical question.

== Pruned decision trees
A regression tree recursively partitions predictor space to reduce within-node squared error. Each terminal region predicts its training-response mean, permitting thresholds and interactions without predeclaring their form. Trees are fitted with minimum terminal-node size 20, minimum split size 40, and maximum depth 12. Their internal automatic cross-validation is disabled because the explicit grouped inner folds supply the validation design.

Candidate pruning complexity parameters are 0, 0.001, 0.003, 0.01, 0.03, and 0.1. The one-standard-error rule selects among them. For classification, the tree uses the binary high-view outcome and supplies terminal-node probabilities; pruning is selected by inner Brier loss. A tree can capture nonlinear structure, but aggressive pruning can leave very little complexity, and flexibility alone does not guarantee good transfer to held-out channels.

#pagebreak()
== Bootstrap aggregation (bagging)
Bagging draws repeated row-bootstrap samples from the training partition, fits a tree to each sample, and averages their predictions:
$ hat(f)_("bag")(x) = frac(1, B) sum_(b=1)^B hat(f)_b(x), quad B = 200. $
For regression the averaged values are predicted log views. For classification the averaged values are class probabilities, followed by the common 0.5 decision cutoff. All predictors remain eligible at every split; this is bagging, not random forest.

The component trees use minimum terminal-node size five, minimum split size ten, maximum depth 20, and zero pruning complexity. The ensemble size and these settings are fixed, not chosen by outer test performance. Ordinary row bootstraps are used within training sets; channel grouping is enforced in evaluation, not in bootstrap construction. Out-of-bag error is not used as an estimate of unseen-channel performance.

Averaging can reduce the variance of unstable trees but cannot supply missing channel or content information. A saved 100-versus-200-tree check gives log-view RMSEs of 1.803 and 1.801. The root mean square change in log predictions is 0.087, and the corresponding probability change is 0.019. These are finite-ensemble stability checks, not proof that 200 trees is optimal.

== Logistic regression
Logistic regression models high-view probability $p_i$ through
$ ln(frac(p_i, 1 - p_i)) = beta_0 + sum_(j=1)^p x_(i j) beta_j. $
The coefficients are fitted by binomial maximum likelihood on the same training-derived features. This is an unpenalized logistic model, not the continuous ridge model applied to a binary target. All outer fits converged without recorded warnings.

The output is a probability, not a predicted view count. ROC-AUC assesses ranking across thresholds, while recall, F1, and classification error depend on the chosen 0.5 cutoff. No class resampling or threshold optimization is performed. This distinction is important because approximately three quarters of held-out videos are negative: high overall accuracy can coexist with almost no detection of the positive class.

== Association analysis
A separate OLS model is fitted to all cleaned videos to describe adjusted log-view associations. Its covariance uses the CR1 channel-clustered correction and intervals based on a t distribution with 2,197 degrees of freedom. Continuous-feature coefficients refer to a one-sample-standard-deviation change; disabled-feature indicators are converted back to a false-to-true change. Reported p-values are unadjusted exploratory quantities. Cluster adjustment addresses within-group dependence, not confounding, selection into Trending, or causal identification.

#pagebreak()
== Evaluation metrics and temporal stress test
For observed outcomes $y_i$ and held-out predictions $hat(y)_i$, the regression metrics are
$ "RMSE" = sqrt(frac(1, n) sum_(i=1)^n (y_i - hat(y)_i)^2), $
$ "MAE" = frac(1, n) sum_(i=1)^n abs(y_i - hat(y)_i), quad
R^2 = 1 - frac(sum_(i=1)^n (y_i - hat(y)_i)^2, sum_(i=1)^n (y_i - overline(y))^2). $
RMSE emphasizes large errors; MAE measures average absolute error. Log-view errors are in natural-log units, not numbers of views. Rate errors are reported in percentage points. The main regression metrics are computed from pooled out-of-fold predictions, not averages of ten rounded summary values. Fold RMSE standard deviations describe variation across splits, not independent-sample confidence intervals.

For classification, the principal ranking summary is the unweighted mean of the ten fold ROC-AUCs. An AUC of 0.5 denotes chance ranking. Pooled average precision (AP) summarizes the stepwise precision–recall curve and is sensitive to prevalence. Brier loss is the average squared difference between probability and binary outcome. Recall is the fraction of actual positives detected, F1 combines precision and recall, and error is the fraction misclassified. The displayed pooled curves and pooled threshold metrics are not interchangeable with mean fold AUC.

The temporal stress test uses videos whose final trending snapshot precedes May 1, 2018, for training, and videos first observed trending on or after that date for testing. This produces 5,454 training videos and 708 test videos, excluding 186 videos that span the boundary. Inner tuning uses only the earlier training subset. Unlike the main cross-validation, this test permits recurring channel groups: 589 of the 708 test videos come from groups seen in training.

The temporal test therefore asks a different question from channel-grouped cross-validation. It checks transfer between periods under this sample construction, not simultaneous transfer to later periods and wholly new channels. The test outcome mean is used only in the denominator of its reported $R^2$; it is not a baseline forecast available at training time.

= Results
== Main log-view model comparison
#figure(tab("main.csv", (1.4fr, 1fr, 1fr, 1fr, 1fr)),
  caption: [Pooled out-of-fold log-view performance. The last column is the standard deviation of the ten fold RMSEs. Lower RMSE and MAE are better; higher coefficients of determination are better.])

OLS achieves the smallest observed RMSE and MAE. Relative to the mean baseline, its RMSE reduction is 4.5%, not a 4.5-percentage-point increase in accuracy. Its $R^2$ of 0.087 leaves most log-view variation unexplained. The slightly negative baseline $R^2$ is possible because each fold uses a training mean rather than the pooled evaluation mean.

#pagebreak()
== Comparison, tuning, and prediction behavior
#plot("performance.svg", [Held-out errors for the five regression predictors, including the constant baseline. Diamonds show pooled metrics; open circles show individual-fold metrics.])

Ridge selects $lambda = 1$ in all ten outer log-view fits under the stated objective. Its RMSE is 1.786 and $R^2$ is 0.071. Thus, regularization does not improve the primary held-out comparison, even though it constrains coefficient size. This does not establish that coefficient stabilization is useless in other data or under different losses.

Pruned regression trees select complexity 0.01 in eight folds and 0.03 in two folds. The resulting trees contain four and two leaves, respectively. Their RMSE is also 1.786 after rounding, with $R^2 = 0.071$. The similarity to ridge is a numerical result, not evidence that the models represent the same relationships.

Bagging gives RMSE 1.801 and $R^2 = 0.055$, worse than the other fitted regression alternatives in the main comparison. Averaging 200 trees does not overcome the task’s limited metadata signal. The available comparison does not isolate the cause of bagging’s higher error, so it should not be attributed confidently to one mechanism such as overfitting or correlation without further diagnostics.

The gaps between the fitted methods are small compared with fold-to-fold variation. Because folds share training observations, their errors are dependent. No decisive superiority test or population-wide ranking is established. “OLS had the lowest observed error in this design” is supported; “OLS is universally the best model for YouTube” is not.

#plot("predictions.svg", [Observed versus out-of-fold predicted log views. The dashed diagonal marks perfect prediction. The four panels share the same interpretation, although each panel’s limits follow its displayed values.])

Predictions occupy narrower ranges than the observations, especially for the pruned trees. This is consistent with models missing much of the variation at both ends of the outcome distribution. The plot provides evidence of limited individual-video prediction, not just a ranking among aggregate errors.

#pagebreak()
== Residual behavior and adjusted associations
#plot("diagnostics.svg", [OLS out-of-fold residuals against predictions and their normal Q–Q plot. Residuals are observed minus predicted log views.])

The residual display shows that large misses remain after log transformation; the Q–Q plot also indicates departures from an ideal normal residual pattern in the tails. These diagnostics do not invalidate a held-out RMSE calculation, which does not require normally distributed residuals. They do caution against interpreting a small average gain as uniformly accurate prediction or treating conventional independent-error inference as sufficient.

#figure(tab("inference.csv", (2.3fr, 1fr, 1.8fr, .8fr)),
  caption: [Selected adjusted OLS coefficients with 95% channel-clustered intervals and unadjusted exploratory p-values. Category and weekday controls are included in the fitted model but omitted from this selected display.])

Tag count has an adjusted coefficient of 0.298 log units per standard deviation (approximately 12.2 tags), with interval [0.213, 0.382]. Title characters have coefficient −0.177 per standard deviation (approximately 19.7 characters), with interval [−0.337, −0.018]. Other displayed intervals span zero.

The title-character coefficient holds word count and all other controls fixed; it is not evidence that shortening any title increases views. Both associations may reflect unmeasured channel or content characteristics. Intervals are not adjusted for multiple comparisons and do not establish intervention effects. Detectable associations can coexist with weak held-out prediction: significance, interpretation, and predictive quality answer different questions.

#pagebreak()
== High-view classification
#figure(tab("classification.csv", (1.5fr, 1.2fr, .8fr, .8fr, .8fr, .9fr, .9fr)),
  caption: [High-view classification. Mean AUC is the mean fold ROC-AUC; AP, error, F1, recall, and Brier loss use pooled held-out predictions. The decision threshold is 0.5.])

Logistic regression has the highest mean ROC-AUC, 0.673, with fold standard deviation 0.031. This means modest ranking discrimination, not 67.3% accuracy. Its Brier loss of 0.176 improves upon the constant probability baseline’s 0.188. However, recall at the fixed probability cutoff is only 0.055.

#figure(tab("confusion.csv", (1.6fr, 1fr, 1fr, 1fr, 1fr)),
  caption: [Pooled confusion counts at probability 0.5. TN and TP are true negatives and positives; FP and FN are false positives and negatives.]
)

Logistic regression detects only 88 of 1,591 actual positives, missing 1,503. Its error rate of 25.5% is slightly higher than the all-negative baseline’s 25.1%. Bagging detects 252 positives (15.8% recall), but creates 298 false positives and has mean fold AUC 0.637. No classifier is simultaneously superior on every criterion.

The one-standard-error rule selects a root-only classification tree in every outer fold, with complexity 0.1. Its predictions therefore behave like the majority baseline at the 0.5 cutoff, yielding zero recall and fold AUC 0.5. This is an observed outcome of the pruning procedure, not evidence that the method was omitted.

#plot("classification.svg", [Pooled cross-fitted ROC and precision–recall curves. Curves summarize all held-out predictions; the table’s primary AUC column averages fold AUCs. Dashed lines mark chance ROC ranking and pooled positive prevalence.])

A lower decision threshold might increase recall, generally at the cost of more false positives. Choosing it would require a defined decision objective and training-only validation. The present analysis neither selects a new threshold using these held-out outcomes nor claims practical detection performance at 0.5.

#pagebreak()
== Engagement rates
#figure(tab("rates.csv", (1.5fr, 1fr, 1.1fr, 1.1fr, .9fr)),
  caption: [Held-out engagement-rate prediction. RMSE and MAE are percentage-point (pp) errors, not relative percentage errors. Bagging was not fitted for these outcomes.])

For like rate, OLS reduces RMSE from 2.450 percentage points for the mean baseline to 2.192 and achieves $R^2 = 0.199$. Ridge is close at 2.212 percentage points and $R^2 = 0.184$. The pruned tree performs less well than either linear alternative but still improves upon the baseline, with $R^2 = 0.119$.

For comment rate, predictive improvement is much smaller. OLS attains RMSE 0.503 percentage points and $R^2 = 0.055$, compared with baseline RMSE 0.517. Ridge and the tree are approximately baseline-level. These results reinforce the distinction between engagement behaviors rather than supporting a single general “popularity” score.

Rate models minimize squared error on observed ratios; predictions are not clipped to the unit interval. They may therefore produce values outside zero and one. Videos are equally weighted even though a ratio from a low-view video has a different denominator from a ratio based on millions of views. Disabled interactions also create zeros for reasons other than low audience interest. These are limitations of the rate formulation, not effects eliminated by including the status flags.

== Supplementary original-scale view errors
#figure(tab("raw.csv", (1.5fr, 1.5fr, 1.5fr)),
  caption: [Original-view-count errors after nonnegative, uncorrected inverse transformation of log predictions. These are supplementary metrics, not separately trained raw-view models.])

OLS has the smallest displayed original-scale MAE, but bagging has the smallest original-scale RMSE. This does not contradict OLS’s lowest log-view RMSE: the scales weight errors differently, especially for huge counts. The inverse transformation is not a bias-corrected conditional mean estimator, so these numbers should not be presented as the performance of models trained to estimate mean raw views.

#pagebreak()
== Later-period transfer
#figure(tab("temporal.csv", (1.2fr, 1.1fr, 1.2fr, 1.1fr, 1.1fr)),
  caption: [Temporal stress test versus the main cross-validation RMSE. The temporal coefficient of determination uses the later test sample’s mean only as its evaluation reference. All error columns are on the log-view scale.])

All five temporal $R^2$ values are negative, ranging from −1.865 for the training-mean baseline to −1.425 for bagging. Although bagging has the lowest temporal RMSE, 1.855, none of the methods is successful relative to a constant equal to the later test sample’s mean. That constant is a retrospective metric reference, not a forecast known before testing.

The average log-view outcome shifts from 12.762 in the training subset to 14.389 in the later test subset. The later sample is both smaller and differently constructed: videos crossing the date boundary are removed, and videos first appearing near the end of collection have truncated follow-up. The observed failure may reflect distribution change, unequal observation windows, or other differences. The reported metrics cannot identify one cause.

The ordering of methods also changes: OLS has the lowest grouped-cross-validation RMSE, while bagging has the lowest temporal RMSE. Thus, a “best” method depends on the evaluation question and loss. Neither ranking establishes stable future performance. A more realistic deployment study would specify a fixed forecast horizon and evaluate multiple chronological windows.

= Discussion and Limitations
The combined evidence supports a modest conclusion. Metadata carries information about variation among already-trending videos, but this representation does not explain most individual outcomes. The categorical and text features are easy to construct and useful for initial exploration; they are not substitutes for channel audience size, promotion, content, or changes in recommendation and viewing behavior.

The strongest primary comparison favors a simple additive model, but it does not prove that the true process is linear. A nonlinear process can remain difficult for these trees when predictors omit important information or grouping changes the generalization task. Equally, failure of ridge to improve RMSE does not imply the absence of predictor correlation.

Several limitations affect interpretation. Selection into Trending constrains generalization and can distort relationships relative to the full upload population. Final observed snapshots measure different video ages. Snapshot metadata can change after upload. Channel-title grouping is imperfect, and video-weighted metrics do not describe the average channel. The main folds reflect one allocation rather than repeated independent datasets. Full-data association intervals are exploratory, and their precision does not remove unmeasured confounding.

#pagebreak()
= Conclusion and Future Directions
The study implemented five course methods across three related tasks using a shared, auditable preparation pipeline. For the primary task, predicting log views among U.S. trending videos, OLS had the lowest observed out-of-fold RMSE, 1.771, approximately 4.5% below the mean baseline. Its $R^2$ of 0.087 shows that improvement over a trivial predictor is not the same as strong individual-video forecasting. Ridge, pruned trees, and bagging did not improve the main log-view comparison.

Logistic regression offered modest discrimination of high-view videos, but the fixed decision threshold detected only 5.5% of positives. Like-rate prediction showed more metadata signal than comment-rate prediction. The temporal test was unfavorable for every method and showed why historical cross-validation alone is insufficient evidence of future reliability.

The inferential and predictive results should be kept distinct. Tags and title characters had adjusted associations with log views, but these estimates do not identify causal effects of editing metadata. No conclusion applies directly to the probability that an arbitrary upload will appear on Trending.

Future development should prioritize the following:
+ *Comparable outcomes:* Measure views and engagement after a fixed interval following upload, rather than at unequal final snapshots.
+ *Additional information:* Include channel-size measures and content representations recorded before the prediction time; ensure any historical audience measure is genuinely available then.
+ *Broader sampling:* Include nontrending uploads if the intended question concerns entry into Trending or general upload performance.
+ *Temporal evaluation:* Use newer data and rolling chronological tests, separating familiar-channel forecasting from new-channel generalization.
+ *Decision-aligned classification:* Define the costs of missed positives and false alarms, assess calibration, and select thresholds on training/validation data.
+ *Appropriate rate modeling:* Examine bounded or denominator-aware alternatives and distinguish disabled interactions from voluntary noninteraction.
+ *Further model comparisons:* Investigate other applicable course methods using the same leakage controls and clearly defined losses, rather than adding complexity solely to enlarge the method list.

Overall, metadata tells part of the story. The primary contribution is a carefully bounded comparison showing where these methods extract signal, where they do not, and which data and evaluation changes are needed before making stronger claims.

= References
[1] Mitchell J. _Trending YouTube Video Statistics._ Kaggle dataset, U.S. daily video file and category lookup.
#link("https://www.kaggle.com/datasets/datasnaek/youtube-new")

[2] James, G., Witten, D., Hastie, T., and Tibshirani, R. (2021).
_An Introduction to Statistical Learning: with Applications in R_, second edition. Springer. Methodological background for regression, classification, resampling, regularization, and tree ensembles.
#link("https://www.statlearning.com/")

[3] Silverwing project repository. Source code and project materials.
#link("https://github.com/gamersekofy/silverwing")

#pagebreak()
#heading(numbering: none)[Appendix A. Reproducibility and Code Supplement]
All analysis code is supplied separately rather than printed in the report. The supplement contains the scripts used for data acquisition, shared cleaning, exploratory visualization, model fitting, validation, numerical checks, and result presentation. This separation keeps executable commands out of the main academic narrative and avoids manually transcribing model output.

#figure(
  table(columns: (2fr, 3fr),
    table.header([*File or group*], [*Purpose*]),
    [analysis/download_data.R], [Public-data retrieval and checksum verification],
    [analysis/fetch_data.sh], [Compatibility entry point for the downloader],
    [analysis/data_core.R], [Shared import, ordered cleaning, and baseline features],
    [analysis/clean_eda.R], [First-milestone exploratory analysis],
    [analysis/profile_data.R; analysis/report_numbers.R], [Profiling and descriptive report summaries],
    [analysis/ppr2_data.R], [Training-only features and grouped folds],
    [analysis/ppr2_models.R], [Five model families, tuning, metrics, clustered inference],
    [analysis/ppr2_run.R], [Outer evaluation and temporal stress test],
    [analysis/ppr2_present.R], [Saved-result tables and model figures],
    [analysis/final_figures.R; analysis/final_report_assets.R], [Final-report exploratory figures and asset assembly],
    [analysis/tests/], [Numerical, preprocessing, leakage, and saved-output audits],
  ),
  caption: [Code-supplement inventory. File names identify source artifacts; no executable commands are embedded in this report.]
)

Model fitting requires R with the recommended rpart package; the recorded run used R 4.6.1. The historical exploratory script additionally uses its declared plotting dependencies. The final-report exploratory plots use base R and the shared preparation module. Typst is needed to compile the report, not to fit the statistical models. Exact recorded runtime information is included with the saved results.

The supplement README gives ordinary R and Typst execution instructions, dependency notes, and the order of operations. The report source reads the supplied formatted result tables; the model plots are exported vector graphics, not screenshots of terminal output or presentation slides. Full-precision held-out predictions and tabular results are retained for independent metric checks.

For this final synthesis, numerical kernel and leakage tests were executed, and independent saved-output audits were rerun successfully. Preparation and descriptive summaries were also executed to export the final exploratory figures. The existing fitted predictions were reused rather than representing this document revision as a new full model refit. The original analysis used fresh ten-fold fits and the temporal fit after reconciliation with the shared first-milestone preparation.

An independent audit checks unique held-out coverage, group membership, response identities, residual-based regression metrics, ROC area, training-only class cutoffs, confusion totals, and temporal membership. Passing these checks establishes consistency of the reported artifacts, not causal validity or future predictive reliability.
