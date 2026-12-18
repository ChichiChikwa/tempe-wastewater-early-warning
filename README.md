# An Early-Warning System for Tempe’s Opioid Crisis

**STAT 2560 Final Project, Brown University, December 2026**
Mirriam (Chisunta) Chikwamu, Kaya Dua and Emily Han

**Question:** Can opioid levels in Tempe’s wastewater predict next week’s drug-related emergency calls in the same area?

**Answer in short:** Not with this data. No lag was consistent across areas, most drug effects were negative, and the best one-week-ahead forecast came from a count model *without* wastewater (MAE 0.98 calls per week). See `outputs/reports/report.pdf`.

---

## Quick start: reproduce everything

1. Open `tempe-wastewater-early-warning.Rproj` in RStudio. This sets the project folder, so every file path works.
2. In the R console, install the exact package versions used:

   ```r
   renv::restore()
   ```
   
3. Run the whole pipeline:

   ```r
   source("run_all.R")
   ```

`run_all.R` renders every step in order, **each in a new R session**, and stops with the step’s name if anything fails. It takes about 3 minutes on a laptop (Step 04 is the slowest). All PDFs are written to `outputs/reports/`, and the final report is `outputs/reports/report.pdf`.

To rebuild only the report after editing its text, open `report.Rmd` and click **Knit**. It reads saved results, so this takes seconds.

---

## Requirements

- **R 4.5.3** (versions in `renv.lock`; `renv::restore()` installs them).
- **A LaTeX installation** to make PDFs. If you do not have one: `install.packages("tinytex"); tinytex::install_tinytex()`.
- **Internet** for two parts only: the census-tract map in Step 01 (downloaded by `tigris`) and the wastewater area boundaries in Step 00 (City of Tempe ArcGIS). Everything else runs offline.
- Main packages: `forecast`, `tseries` (time series), `MASS` (negative binomial), `tidyverse`, `patchwork`, `here`, `sf`, `tigris`, `lubridate`, `hexbin`, `rmarkdown`, `knitr`, `xfun`.

---

## Data

The merged dataset used by the analysis is included: `data/processed/final merged dataset.csv`.

The raw data is **not included** (the files are large). To rebuild the merged dataset from raw data (Step 00):

| File | Source | Save as |
|---|---|---|
| Drug-related calls for service, 2022–2024 | 2026 Data4Good Analytics Competition, Kaggle: https://www.kaggle.com/competitions/2026-data-4-good-analytics-competition | `data/raw/train.csv` |
| Drug-related calls for service, 2025 | Same competition | `data/raw/test.csv` |
| Wastewater opioid biomarkers | City of Tempe Open Data, “Biomarker Opioids”: https://data.tempe.gov/datasets/8d7952f468e245cbbafb05f4ee3cf354 | `data/raw/wastewater.csv` |

Then set `rebuild_data <- TRUE` at the top of `run_all.R`. By default it is `FALSE`, and the pipeline starts from the included merged dataset.

---

## The pipeline

Each step reads only files saved by an earlier step and saves its own results to files. No step depends on objects left in memory.

| Step | File | What it does | Reads | Writes |
|---|---|---|---|---|
| 00 | `analysis/00_build_data.Rmd` | Filters drug calls, matches each call to a wastewater area (point-in-polygon), merges calls and wastewater by area and week | `data/raw/*` | `data/processed/final merged dataset.csv` |
| 01 | `analysis/01_eda.Rmd` | Exploratory analysis: categorical, continuous, temporal and bivariate | merged dataset | `outputs/figures/cat_*`, `temporal_*`, `cont_*`, `bivariate_*` |
| 02 | `analysis/02_lag_selection.Rmd` | ACF/PACF, stationarity tests, direct and prewhitened cross-correlations at lags 0–4, and a simulation of lag recovery | merged dataset | `outputs/figures/lag_heat_*.png`, `simulation_plot.png`, `outputs/task8_candidates.csv` |
| 03 | `analysis/03_features.Rmd` | One row per area-week, true zero weeks, `log(1 + pnml)` for 5 drugs at lags 0–4 inside each area, past weeks only, carry-forward for missing weeks | merged dataset | `data/processed/model_data_lagged.csv` / `.rds` |
| 04 | `analysis/04_models.Rmd` | ARIMA and ARIMAX in each area, AICc comparison, Ljung–Box residual checks | lagged data | `analysis/arima_arimax_results.rds`, `analysis/model_specifications.csv`, `outputs/model_aicc_comparison.csv`, `outputs/final_model_diagnostics.csv`, residual PDFs |
| 05 | `analysis/05_forecast.Rmd` | Rolling one-week-ahead forecasts on the last 12 weeks; Poisson/negative binomial count models; MAE, RMSE, Diebold–Mariano tests | Step 04 results | `analysis/forecasts_test_weeks.rds`, `outputs/final_comparison_table.csv`, `outputs/figures/p3_*.png` |
| — | `report.Rmd` | Final report; only reads saved tables and figures | all outputs | `outputs/reports/report.pdf` |

---

## Folder structure

```
tempe-wastewater-early-warning/
├── README.md                  this file
├── run_all.R                  runs the whole pipeline
├── report.Rmd                 final report
├── renv.lock, renv/, .Rprofile   package versions (renv)
├── tempe-wastewater-early-warning.Rproj
├── analysis/                  steps 00–05 and their saved model results
├── data/
│   ├── raw/                   raw downloads (not included; see Data)
│   └── processed/             merged and modeling datasets
└── outputs/
    ├── figures/               all figures
    ├── reports/               PDF of every step and the final report
    └── *.csv                  result tables used in the report
```

---

## Team workflow (GitHub)

1. **Pull** before you start: `git pull`.
2. Commit often, with clear messages.
3. **Pull, then push** when done.
4. After pulling package changes, run `renv::restore()`.
