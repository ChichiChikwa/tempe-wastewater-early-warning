# run_all.R -------------------------------------------------------------
# Rebuilds the whole project, in order, from the data to the final report.
# Each step runs in its own NEW R session, so nothing left in memory can
# hide a bug. If a step fails, the script stops and names the step.
#
# How to use:  open the .Rproj, then run  source("run_all.R")
# Knitted PDFs go to outputs/reports/.

library(here)

# Step 00 needs the raw files in data/raw/ (train.csv, test.csv,
# wastewater.csv) and an internet connection for the area map.
# Leave FALSE to start from data/processed/final merged dataset.csv.
rebuild_data <- FALSE

steps <- c(
  "analysis/00_build_data.Rmd",     # Emily:    merge calls + wastewater
  "analysis/01_eda.Rmd",            # everyone: exploratory analysis
  "analysis/02_lag_selection.Rmd",  # Kaya:     which lags to try
  "analysis/03_features.Rmd",       # Chisunta: lagged drug variables
  "analysis/04_models.Rmd",         # Emily:    ARIMA / ARIMAX
  "analysis/05_forecast.Rmd",       # Chisunta: forecasts + count models
  "report.Rmd"                      # everyone: final report
)
if (!rebuild_data) steps <- steps[-1]

out_dir <- here("outputs", "reports")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

for (s in steps) {
  message("\n==== Running ", s, " ====")
  t0 <- Sys.time()
  ok <- tryCatch({
    xfun::Rscript_call(rmarkdown::render,
                       list(input = here(s), output_dir = out_dir, quiet = TRUE))
    TRUE
  }, error = function(e) { message("ERROR: ", conditionMessage(e)); FALSE })
  if (!ok) stop("Pipeline stopped at ", s, ". Fix this step, then run again.")
  message("done in ", round(as.numeric(difftime(Sys.time(), t0, units = "secs"))), " s")
}
message("\nPipeline finished. Reports are in outputs/reports/")
