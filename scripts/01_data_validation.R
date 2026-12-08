# Preserve source data; fail on invalid records rather than silently dropping them.
e <- new.env()
data("retinopathy", package = "survival", envir = e)
raw <- e$retinopathy
write.csv(raw, "data/raw_data.csv", row.names = FALSE)
required <- c("id", "laser", "eye", "age", "type", "trt", "futime", "status", "risk")
stopifnot(all(required %in% names(raw)))
missing <- data.frame(variable = names(raw), n_missing = colSums(is.na(raw)))
write.csv(missing, "reports/missingness.csv", row.names = FALSE)
pairs <- split(raw, raw$id)
pair_ok <- vapply(pairs, function(z) nrow(z) == 2 && setequal(z$trt, c(0,1)) &&
  all(vapply(z[c("age", "type", "laser", "eye")], function(x) length(unique(x)) == 1, logical(1))), logical(1))
checks <- data.frame(check = c("No missing values", "Unique patient-treatment keys", "Valid patient pairs",
 "Valid binary codes", "Nonnegative finite follow-up", "Finite age and risk"),
 passed = c(!anyNA(raw), !anyDuplicated(raw[c("id", "trt")]), all(pair_ok),
 all(raw$trt %in% 0:1 & raw$status %in% 0:1), all(is.finite(raw$futime) & raw$futime >= 0),
 all(is.finite(raw$age) & raw$age >= 0 & is.finite(raw$risk))))
write.csv(checks, "reports/data_quality_report.csv", row.names = FALSE)
if (!all(checks$passed)) stop("Data validation failed. Review reports before analysis.")
df <- raw
df$treatment <- factor(df$trt, levels = 0:1, labels = c("Control", "Laser"))
df$type <- factor(df$type)
write.csv(df, "data/analysis_data.csv", row.names = FALSE)
patient <- raw[!duplicated(raw$id), c("id", "age", "type", "laser", "eye")]
write.csv(patient, "data/patient_data.csv", row.names = FALSE)
