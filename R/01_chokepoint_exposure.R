# Exposure of one country and of the EU to maritime chokepoints
# Run from the repository root.

library(readr)
library(dplyr)

# ---- Settings to change ------------------------------------------------------
data_dir     <- "data/raw"
output_dir   <- "output"
country_iso3 <- "ITA"      # country to analyse (ISO3 code)
country_name <- "italy"    # used in the output file names
top_n        <- 10         # chokepoints shown in the console

eu_countries <- c(
  "AUT", "BEL", "BGR", "HRV", "CYP", "CZE", "DNK", "EST", "FIN",
  "FRA", "DEU", "GRC", "HUN", "IRL", "ITA", "LVA", "LTU", "LUX",
  "MLT", "NLD", "POL", "PRT", "ROU", "SVK", "SVN", "ESP", "SWE"
)

# ---- Functions ---------------------------------------------------------------

# Sum the national flows by chokepoint, then recalculate the shares
calculate_eu_chokepoints <- function(data) {
  data |>
    filter(iso3 %in% eu_countries) |>
    summarise(
      across(c(q, v, q_sea_predict, v_sea_predict, q_canal, v_canal),
             \(x) sum(x, na.rm = TRUE)),
      .by = canal
    ) |>
    mutate(
      iso3 = "EU",
      share_canal_v_mar   = v_canal / v_sea_predict,
      share_canal_q_mar   = q_canal / q_sea_predict,
      share_canal_v_trade = v_canal / v,
      share_canal_q_trade = q_canal / q
    ) |>
    select(all_of(names(data)))
}

# Rank chokepoints by their share of maritime trade quantity
print_top_chokepoints <- function(data, label) {
  cat("\nTop ", top_n, " chokepoints - ", label, "\n", sep = "")
  data |>
    arrange(desc(share_canal_q_mar)) |>
    slice_head(n = top_n) |>
    select(canal, share_canal_v_mar, share_canal_q_mar) |>
    print(n = top_n)
}

# ---- Analysis ----------------------------------------------------------------
for (flow in c("import", "export")) {
  dependency <- read_csv(
    file.path(data_dir, paste0("country_", flow, "_dependency.csv")),
    show_col_types = FALSE
  )
  country_result <- filter(dependency, iso3 == country_iso3)
  eu_result      <- calculate_eu_chokepoints(dependency)

  write_csv(country_result,
            file.path(output_dir, paste0(country_name, "_", flow, "_chokepoints.csv")))
  write_csv(eu_result,
            file.path(output_dir, paste0("eu_", flow, "_chokepoints.csv")))

  print_top_chokepoints(country_result, paste(country_iso3, flow))
  print_top_chokepoints(eu_result, paste("EU", flow))
}
