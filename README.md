# Maritime Chokepoint Exposure

How much do Italy and the European Union depend on maritime chokepoints such as the Suez Canal
or the Strait of Gibraltar? This project uses R and open research data to extract the figures for
Italy and to build an EU aggregate, separately for imports and exports.

## Questions

1. Which chokepoints carry the largest share of Italy's maritime imports and exports?
2. How does the picture change for the EU as a whole?

## Contents

| Path | Content |
|---|---|
| `R/01_chokepoint_exposure.R` | Settings, functions and analysis |
| `data/raw/` | Original data files |
| `data/DATA_SOURCES.txt` | Source, links and variables |
| `output/italy_import_chokepoints.csv` | Italy, imports |
| `output/italy_export_chokepoints.csv` | Italy, exports |
| `output/eu_import_chokepoints.csv` | EU aggregate, imports |
| `output/eu_export_chokepoints.csv` | EU aggregate, exports |

## Method

- **Italy.** The rows for Italy are selected from the source files without changes.
- **EU.** Trade flows of the member states are summed for each chokepoint. The shares are then recalculated from the totals, not averaged across countries.
- **Ranking.** Chokepoints are ranked by `share_canal_q_mar`, the share of maritime trade quantity that passes through each of them.

| Variable | Meaning |
|---|---|
| `q`, `v` | Total trade, quantity and value |
| `q_sea_predict`, `v_sea_predict` | Estimated maritime trade |
| `q_canal`, `v_canal` | Trade through the chokepoint |
| `share_canal_q_mar`, `share_canal_v_mar` | Share of maritime trade |
| `share_canal_q_trade`, `share_canal_v_trade` | Share of total trade |

## Usage

1. Install the packages: `install.packages(c("readr", "dplyr"))`. R 4.1 and dplyr 1.1 or later are required.
2. To study another country, change `country_iso3` and `country_name` at the top of the script.
3. Run from the repository root:

```r
source("R/01_chokepoint_exposure.R")
```

## Limitations

- The data are model estimates based on 2022 trade. They do not reflect later rerouting, such as the Red Sea crisis.
- Shares cannot be added up across chokepoints: the same shipment can pass through several of them.
- Luxembourg is not in the source data, so the EU aggregate covers 26 member states.
- The EU figures are sums of national figures. Trade between member states is not removed.
- A few minor passages (Luzon, Mindoro and Ombai straits, Taiwan East) have no row for some member states. Their EU shares are slightly overstated or, for Taiwan East, unreliable; all are below 0.1%.
- Exposure is not the same as risk: the probability of a disruption is not considered.

## Source

Verschuur, J. and Hall, J. W., *Maritime chokepoint dependencies and systemic risks*, Zenodo,
https://doi.org/10.5281/zenodo.19663059 (CC BY 4.0). See `data/DATA_SOURCES.txt`.
