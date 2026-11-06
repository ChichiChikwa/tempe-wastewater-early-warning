# tempe-wastewater-early-warning

Data4Good 2026 (Civic AI with Tempe): can opioid levels in Tempe's wastewater predict spikes in opioid-related EMS calls?

**Target metric:** Tempe Performance Measure 1.31, Addressing Opioids
**Values:** Quality, Integrity, Diversity

## Structure
- `data/raw/` untouched downloads (not committed; recreate with `analysis/01_download_clean.qmd`)
- `data/processed/` cleaned data that later steps read
- `R/` shared helper functions (agree with team before editing)
- `analysis/` one file per person/step
- `report.qmd` combines everything into the final report ( we can change it into an rmd)

## Workflow
1. **Pull** before you start.
2. Edit only your own file in `analysis/`.
3. Commit often with clear messages.
4. **Pull, then Push** when done.
5. Merge conflict? Message the group before fixing it.

## Setup
Run `renv::restore()` after cloning to install the same package versions.
