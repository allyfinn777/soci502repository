#Final Datastory
#05-final-EDA

#load packages

library(tidyverse)
library(here)
library(knitr)
library(scales)

#read in clean data

clean_metis_data <- read_csv(
  here(
    "milestone_3_files",
    "clean_data",
    "clean_metis_data.csv"),
  col_types = cols(
    csd_id = col_character(),
    urban_region_id = col_character(),
    census_year = col_integer()))
#glimpse(clean_metis_data)

# Urban=CSDs located within a CMA or CA.
# Rural and small-town=CSDs outside CMAs and CAs,
# identified by missing urban_region_id values.
# exploratory validation is documented in 04-eda.R.
# geography boundaries may change across years

#classify geography regions

clean_metis_data <- clean_metis_data |>
  mutate(
    region_type = case_when(
      !is.na(urban_region_id) ~ "Urban",
      is.na(urban_region_id) ~ "Rural and small-town"))

clean_metis_data |>
  count(census_year, region_type)

#calculate metis population by province and region

metis_by_region <- clean_metis_data |>
  group_by(census_year, province, region_type) |>
  summarise(
    metis_population = sum(metis_population, na.rm = TRUE),
    .groups = "drop")
metis_by_region

#calculate urban share and urban-to-rural ratio

metis_urbanization <- metis_by_region |>
  pivot_wider(
    names_from = region_type,
    values_from = metis_population) |>
  rename(
    urban_metis = Urban,
    rural_metis = `Rural and small-town`) |>
  mutate(
    total_metis = urban_metis + rural_metis,
    urban_share = urban_metis / total_metis * 100,
    urban_rural_ratio = urban_metis / rural_metis)

#metis_urbanization
#kable(metis_urbanization, digits = 2)

# Compare geographical distribution between 2001 and 2021

urbanization_change <- metis_urbanization |>
  filter(census_year %in% c(2001, 2021)) |>
  group_by(province) |>
  arrange(census_year) |>
  summarise(
    urban_share_2001 = first(urban_share),
    urban_share_2021 = last(urban_share),
    urban_share_change = last(urban_share) - first(urban_share),
    urban_population_change = last(urban_metis) - first(urban_metis),
    rural_population_change = last(rural_metis) - first(rural_metis),
    .groups = "drop")

kable(urbanization_change, digits = 1)

# FIGURE 1: urban share of the Métis population

metis_urban_share <- ggplot(
  metis_urbanization,
  aes(
    x = census_year,
    y = urban_share,
    colour = province)
  ) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.5) +
  scale_colour_manual(
    values = c(
      "Alberta" = "#318A92",
      "Manitoba" = "#9B59B6",
      "Saskatchewan" = "#D36A94")
  ) +
  scale_x_continuous(
    breaks = c(2001, 2006, 2011, 2016, 2021)
  ) +
  scale_y_continuous(
    labels = label_percent(scale = 1),
    breaks = seq(50, 75, 5)
  ) +
  labs(
    title = "Métis urbanization across the Prairie provinces",
    subtitle = "Urban share of the reported Métis population, 2001–2021",
    x = "Census year",
    y = "Urban population share",
    colour = "Province"
  ) +
  theme_minimal() +
  theme(legend.position = "bottom")
#print(metis_urban_share)

# FIGURE 2: Metis population concentration

#calcultate metis population concentration within each CSD
clean_metis_data <- clean_metis_data |>
  mutate(
    metis_concentration = if_else(
      total_identity_population > 0,
      metis_population / total_identity_population * 100,
      NA_real_ ))

# Check missing concentration values in 2021
concentration_coverage <- clean_metis_data |>
  filter(census_year == 2021) |>
  summarise(
    total_csd = n(),
    missing_concentration = sum(is.na(metis_concentration)),
    valid_concentration = sum(!is.na(metis_concentration)))

concentration_coverage

#visualize Metis population concentration in 2021
metis_pop_concentration <- ggplot(
  clean_metis_data |>
    filter(
      census_year == 2021,
      total_identity_population > 0,
      !is.na(metis_concentration)
    ),
  aes(
    x = total_identity_population,
    y = metis_concentration,
    colour = region_type,
    shape = region_type
  )
) +
  geom_point(
    position = position_jitter(
      width = 0,
      height = 0.002,
      seed = 123
    ),
    alpha = 0.5,
    size = 1
  ) +
  scale_colour_viridis_d(end = 0.65) +
  facet_wrap(~ province) +
  scale_x_log10(
    labels = comma,
    breaks = c(10, 100, 1000, 10000, 100000, 1000000)
  ) +
  scale_y_continuous(
    labels = label_percent(scale = 1)
  ) +
  labs(
    title = "Métis population concentration across the Prairies",
    subtitle = "Community population size and Métis identity, 2021",
    x = "Community population size (log scale)",
    y = "Métis population concentration",
    colour = "Geographical region",
    shape = "Geographical region"
  ) +
  theme_minimal() +
  theme(
    legend.position = "bottom",
    axis.text.x = element_text(angle = 45, hjust = 1))
#print(metis_pop_concentration)
