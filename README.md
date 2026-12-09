# Zambia's health gains and donor dependence

A dashboard comparing Zambia's progress on key health outcomes since 2000 with eight SADC neighbours, and showing how reliant each country's health system was on external donor funding before the 2025 funding cuts.

**View the dashboard:** https://mrmunyama.github.io/zambia-health-financing-dashboard/

## Research question

How much has Zambia improved its key health outcomes since 2000 compared with its neighbours, and how reliant was its health system on external donor funding when the 2025 cuts arrived?

## Key findings

- Zambia's under-five mortality fell by 68% between 2000 and 2024 (from about 152 to 48 deaths per 1,000 live births), bringing it to the middle of the regional group.
- Its maternal mortality ratio fell by roughly 75% between 2000 and 2023, to one of the lowest in the group.
- In 2023, external sources funded 48% of Zambia's health spending, the third-highest share of the nine countries.

## Data

World Health Organization, Global Health Observatory (GHO), accessed through the GHO OData API. Countries: Zambia, Malawi, Zimbabwe, Mozambique, Tanzania, Angola, Botswana, Namibia and South Africa. Indicator codes and definitions are listed on the dashboard's About page.

Data coverage was verified: all nine countries have complete annual series for each indicator, with no duplicate records, except that Zimbabwe's financing data begin in 2010.

## Repository structure

```
R/01_pull_data.R    Downloads, inspects, filters and combines the eight WHO indicators
R/functions.R       Reusable chart functions
R/02_charts.R       Chart development
data/clean/         Tidy dataset used by the dashboard
index.qmd           Quarto dashboard source
docs/               Rendered dashboard, published with GitHub Pages
notes/              Chart captions
```

## Reproducing the analysis

1. Open `zambia-health-financing-dashboard.Rproj` in RStudio.
2. Install the packages: `install.packages(c("tidyverse", "jsonlite", "ggrepel", "rmarkdown", "knitr"))`.
3. Run `R/01_pull_data.R` to download and prepare the data.
4. Render the dashboard: `quarto render` in the Terminal.

## Limitations

- Most indicators are modelled estimates and are revised as models are updated.
- Latest years differ by indicator (2023–2025).
- Financing data predate the 2025 funding cuts: they show exposure, not impact.
- The sharp rise for Malawi in 2001 appears in the official UN IGME estimates; its cause is not documented here.
- The connection between outcomes and financing is descriptive only.

## Author

Chipo Ngandu Munyama, MSc Medical Statistics (in progress)
