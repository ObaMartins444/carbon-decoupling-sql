# Green growth or offshored emissions?

**Question:** which countries grew their economy while cutting CO2, and does the answer survive once the emissions embedded in trade are counted?

A country can appear to cut emissions by importing carbon-intensive goods instead of making them. This project uses SQL (SQLite) to test for that.

## Findings, 2005 to 2022

117 countries with at least 1 million people and complete data:

| Result | Countries | Share |
|---|---|---|
| GDP up, CO2 down on both territorial and consumption measures | 29 | 24.8% |
| GDP up, CO2 down on territory only | 7 | 6.0% |
| GDP up, CO2 not down | 78 | 66.7% |
| GDP did not grow | 3 | 2.6% |

- 36 countries look "decoupled" on territorial emissions. 7 of them (about 1 in 5) do not once trade is counted.
- The UK had the largest territorial cut in that group: CO2 -45.6% with GDP +21.0%. On a consumption basis the cut is smaller, -34.8%.
- Italy cut territorial CO2 by 32.8% and consumption CO2 by 24.1%, with GDP up only 5.3%.
- The count of countries passing both tests ranges from 22 to 29 across the four time periods tested (`results/05_sensitivity.csv`).

## Limitations

- Descriptive only: it does not show *why* emissions changed.
- Compares start and end years, so a single unusual year can move a country between groups.
- Only 117 of 223 countries and territories in the data qualify, so this is not a global total.
- A fall in CO2 says nothing about whether it is fast enough to meet climate targets.
- CO2 only, not other greenhouse gases.

## How it works

| File | What it does | SQL used |
|---|---|---|
| `sql/01_model.sql` | Types and cleans the data, builds views | `NULLIF`, `CAST`, primary key, self-join, CTE, `CASE` |
| `sql/02_data_coverage.sql` | Checks missing data | `COUNT(column)` vs `COUNT(*)` |
| `sql/03_headline.sql` | Share of countries in each group | window over an aggregate |
| `sql/04_country_ranking.sql` | Ranks the emission cutters | `RANK()` |
| `sql/05_sensitivity.sql` | Tests other time periods | conditional aggregation |
| `sql/06_uk_italy_nigeria.sql` | Three-country time series | `FIRST_VALUE`, rolling average |

## Run it

```
python build.py
```

Needs Python 3 with SQLite 3.28 or newer. No packages to install. Results are written to `results/`.

## Data

[Our World in Data, CO2 and Greenhouse Gas Emissions](https://github.com/owid/co2-data), licensed CC BY 4.0. Emissions come from the Global Carbon Project and GDP from the Maddison Project Database; third-party data is subject to the original providers' terms. `data/owid_co2_subset.csv` is a subset (2000 to 2022, entries with a 3-letter ISO code, 7 columns), downloaded 3 December 2026.
