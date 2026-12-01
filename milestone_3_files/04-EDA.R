#Milestone 3: Metis urbanization across prairies
#04-eda

#load packages

library(tidyverse)
library(here)
library(knitr)
library(scales)

#Read in CLEAN DATA

clean_metis_data <- read_csv(
  here(
    "milestone_3_files",
    "clean_data",
    "clean_metis_data.csv"),
  col_types = cols(
    csd_id = col_character(),
    urban_region_id = col_character(),
    census_year = col_integer()))

#glimpse at the dataset
glimpse(clean_metis_data)
#check dimensions of the dataset
dim(clean_metis_data)
#first 6 rows
head(clean_metis_data)
#slice first 10 observations
clean_metis_data |> 
  slice(1:10)

#EXPLORE MISSING DATA

#count missing values for each variable
colSums(is.na(clean_metis_data))

#explore missing metis population data by census year
clean_metis_data |>
  group_by(census_year) |>
  summarise(
    total_csd = n(),
    missing_metis = sum(is.na(metis_population)),
    percent_missing = round(missing_metis / total_csd * 100, 1))

#Interesting, 2006 has highest proportion of missing metis populatiom
#data, instead of 2011 which was anticipated. These
#Missing data is relatively consistent across census years from 
#11.5-16.1 percent. These percentages represent missing communities not peopl

#explore population sizes of CSDs with missing Métis data
clean_metis_data |>
  filter(is.na(metis_population)) |>
  summarise(
    zero_population = sum(total_population == 0, na.rm = TRUE),
    under_100 = sum(
      total_population > 0 & total_population < 100,
      na.rm = TRUE
    ),
    population_100_or_more = sum(
      total_population >= 100,
      na.rm = TRUE
    ),
    unknown_population = sum(is.na(total_population)))

# LIMITATION---
#explore missing metis population across years
missing_by_year <- clean_metis_data |>
  group_by(census_year) |>
  summarise(
    total_csd = n(),
    missing_metis = sum(is.na(metis_population)),
    percent_missing = round(missing_metis / total_csd * 100, 1))

kable(
  missing_by_year,
  caption = "Missing Métis population data by Census year")

#explore population sizes of CSDs with missing Métis data
missing_by_size <- clean_metis_data |>
  filter(is.na(metis_population)) |>
  summarise(
    total_missing = n(),
    zero_population = sum(total_population == 0, na.rm = TRUE),
    under_100 = sum(
      total_population > 0 & total_population < 100,
      na.rm = TRUE
    ),
    population_100_or_more = sum(
      total_population >= 100,
      na.rm = TRUE
    ),
    unknown_population = sum(is.na(total_population))
  ) |>
  mutate(
    percent_small = round(
      (zero_population + under_100) / total_missing * 100, 1))

kable(
  t(missing_by_size),
  caption = "Population sizes of CSDs with missing Métis data",
  col.names = "Value")

#74.4% of CSD observations with missing Métis data
#have recorded populations below 100 residents.
#Missing values may disproportionately affect smaller communities.
#Missing values will not be replaced with zeros.
#All observations will be retained in the master dataset.

# EXPLORING GEOGRAPHICAL DISTRIBUTION

#explore population coverage of urban identifiers
urban_coverage <- clean_metis_data |>
  group_by(census_year) |>
  summarise(
    total_pop = sum(total_population, na.rm = TRUE),
    urban_pop = sum(
      total_population[!is.na(urban_region_id)],
      na.rm = TRUE),
    percent_urban = round(urban_pop / total_pop * 100, 1))

kable(
  urban_coverage,
  caption = "Population coverage of urban region identifiers")

# CLASSIFY GEOGRAPHICAL REGIONS

#create urban and rural and small-town categories
clean_metis_data <- clean_metis_data |>
  mutate(
    region_type = case_when(
      !is.na(urban_region_id) ~ "Urban",
      is.na(urban_region_id) ~ "Rural and small-town"))

#check geographical classifications
clean_metis_data |>
  count(census_year, region_type)

#Urban classification is based on available CMA/CA identifiers.
#Rural and small-town classification assumes that missing
#identifiers indicate locations outside CMAs and CAs.
#This assumption requires independent validation.
#Geographical boundaries may change across Census years.

# EXPLORING METIS POPULATION TRENDS

#calculate Métis population by province and region
metis_by_region <- clean_metis_data |>
  group_by(census_year, province, region_type) |>
  summarise(
    metis_population = sum(metis_population, na.rm = TRUE),
    .groups = "drop")

kable(
  metis_by_region |>
    select(
      census_year,
      province,
      region_type,
      metis_population),
  caption = "Reported Métis population by province and geographical region")

###Findings: absolute metis population growth in urban centres from 2001-2021
#across all 3 prairie provinces, with alberta the most and sask the least

#calculate geographical distribution of the Métis population
metis_distribution <- metis_by_region |>
  group_by(census_year, province) |>
  mutate(
    percent_metis = round(
      metis_population / sum(metis_population) * 100, 1
    )
  ) |>
  ungroup()

kable(
  metis_distribution |>
    select(
      census_year,
      province,
      region_type,
      metis_population,
      percent_metis),
  caption = "Geographical distribution of the Métis population")

# BUILDING ON MILESTONE @2: PROVINCIAL POPULATION GROWTH

#table 1: calculate reported population totals by province and census year
provincial_population <- clean_metis_data |>
  group_by(census_year, province) |>
  summarise(
    total_population = sum(total_population, na.rm = TRUE),
    metis_population = sum(metis_population, na.rm = TRUE)
  ) |>
  ungroup()

kable(
  provincial_population,
  caption = "Total and reported Métis population by province, 2001–2021")
#print(provincial_population)

#graph 1:  Métis population growth by province and census year
provincial_metis_growth <- ggplot(
  provincial_population,
  aes(
    x = province,
    y = metis_population,
    fill = factor(census_year)
  )
) +
  geom_col(position = "dodge") +
  scale_fill_manual(
    values = c(
      "2001" = "#F4A6C1",
      "2006" = "#E38BB9",
      "2011" = "#C878B8",
      "2016" = "#AD65B7",
      "2021" = "#9B59B6"
    )
  ) +
  scale_y_continuous(labels = comma) +
  labs(
    title = "Métis population growth across the Prairie provinces",
    subtitle = "Reported population counts, 2001–2021",
    x = "Province",
    y = "Métis population",
    fill = "Census year"
  ) +
  theme_minimal() +
  theme(legend.position = "bottom")
#print(provincial_metis_growth)

# VISUALIZING METIS POPULATION GROWTH

#graph 1.2: metis population counts-province and region
metis_population_growth <- ggplot(
  metis_by_region,
  aes(
    x = factor(census_year),
    y = metis_population,
    fill = region_type)
) +
  geom_col(position = "dodge") +
  facet_wrap(~ province) +
  scale_fill_manual(
    values = c(
      "Rural and small-town" = "#F4A6C1",
      "Urban" = "#9B59B6")
  ) +
  scale_y_continuous(labels = comma) +
  labs(
    title = "Métis population growth across the Prairie provinces",
    subtitle = "Reported population counts, 2001–2021",
    x = "Census year",
    y = "Métis population",
    fill = "Geographical region"
  ) +
  theme_minimal() +
  theme(
    legend.position = "bottom",
    axis.text.x = element_text(angle = 45, hjust = 1))
#print(metis_population_growth)

###Findings: absolute metis population growth in urban centres from 2001-2021
#across all 3 prairie provinces, with alberta the most and sask the least

# COMPARING METIS AND TOTAL POPULATION GROWTH

#calculate percentage population growth relative to 2001
comparative_growth_table <- provincial_population |>
  group_by(province) |>
  arrange(census_year) |>
  mutate(
    metis_growth = (metis_population / first(metis_population) - 1) * 100,
    total_growth = (total_population / first(total_population) - 1) * 100
  ) |>
  ungroup()

kable(
  comparative_growth_table,
  digits = 1,
  caption = "Comparative population growth relative to 2001")

#reshape comparative growth data for visualization
comparative_growth_long <- comparative_growth_table |>
  pivot_longer(
    cols = c(metis_growth, total_growth),
    names_to = "population_group",
    values_to = "population_growth")

#graph 1.3: visualize comparative population growth
comparative_population_growth <- ggplot(
  comparative_growth_long,
  aes(
    x = census_year,
    y = population_growth,
    colour = population_group
  )
) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  facet_wrap(~ province) +
  scale_colour_manual(
    values = c(
      "metis_growth" = "#9B59B6",
      "total_growth" = "#F4A6C1"
    ),
    labels = c(
      "Métis population",
      "Total population"
    )
  ) +
  scale_x_continuous(
    breaks = c(2001, 2006, 2011, 2016, 2021)
  ) +
  scale_y_continuous(
    labels = label_percent(scale = 1)
  ) +
  labs(
    title = "Comparative population growth across the Prairie provinces",
    subtitle = "Percentage change relative to 2001",
    x = "Census year",
    y = "Population growth",
    colour = "Population group"
  ) +
  theme_minimal() +
  theme(
    legend.position = "bottom",
    axis.text.x = element_text(angle = 45, hjust = 1)
  )
#print(comparative_population_growth)

# MILESTONE 3: Explore urban/rural divide

# VISUALIZING METIS GEOGRAPHICAL DISTRIBUTION

#graph 2: percentage of metis population by province and region
metis_geo_distribution <- ggplot(
  metis_distribution,
  aes(
    x = factor(census_year),
    y = percent_metis,
    fill = region_type
  )
) +
  geom_col(position = "stack") +
  facet_wrap(~ province) +
  scale_fill_manual(
    values = c(
      "Rural and small-town" = "#F4A6C1",
      "Urban" = "#9B59B6"
    )
  ) +
  scale_y_continuous(
    labels = label_percent(scale = 1)
  ) +
  labs(
    title = "Geographical distribution of the Métis population",
    subtitle = "Prairie provinces, 2001–2021",
    x = "Census year",
    y = "Percentage of Métis population",
    fill = "Geographical region"
  ) +
  theme_minimal() +
  theme(
    legend.position = "bottom",
    axis.text.x = element_text(angle = 45, hjust = 1)
  )

#print(metis_geo_distribution)

###Findings: all three provinces show increasing in urban population
#Interestingly, saskatchewan is growing the fastest

# EXPLORE METIS POPULATION CONCENTRATION

#calculate metis population concentration within each CSD
clean_metis_data <- clean_metis_data |>
  mutate(
    metis_concentration = if_else(
      total_identity_population > 0,
      metis_population / total_identity_population * 100,
      NA_real_))

#graph 3: metis population concentration in 2021 ONLY
metis_pop_concentration <- ggplot(
  clean_metis_data |>
    filter(census_year == 2021),
  aes(
    x = total_identity_population,
    y = metis_concentration,
    colour = region_type
  )
) +
  geom_point(alpha = 0.4, size = 1.5) +
  facet_wrap(~ province) +
  scale_colour_manual(
    values = c(
      "Rural and small-town" = "#F4A6C1",
      "Urban" = "#9B59B6"
    )
  ) +
  scale_x_log10(
    labels = comma,
    breaks = c(10, 100, 1000, 10000, 100000, 1000000)
  ) +
  scale_y_continuous(labels = label_percent(scale = 1)) +
  labs(
    title = "Métis population concentration across the Prairie provinces",
    subtitle = "Community population size and Métis identity, 2021",
    x = "Total identity population (log scale)",
    y = "Métis population concentration",
    colour = "Geographical region"
  ) +
  theme_minimal() +
  theme(
    legend.position = "bottom",
    axis.text.x = element_text(angle = 45, hjust = 1)
  )

print(metis_pop_concentration)
#202 CSDs have missing Métis concentration values in 2021
#These observations are retained in the dataset but cannot be plotted

###Findings: Saskatchewan has several rural and small-town CSDs with Métis 
#concentrations between approximately 50% and 80%.
#Manitoba has some CSDs approaching 45%.
#Alberta has some CSDs approaching 35%.
#Larger cities appear to have comparatively lower Métis concentrations, 
#despite having substantial absolute Métis populations.

# IDENTIFYING HIGH METIS POPULATION CONCENTRATIONS

#identify the five CSDs with the highest metis concentration each province 2021
top_metis_concentration <- clean_metis_data |>
  filter(
    census_year == 2021,
    !is.na(metis_concentration)
  ) |>
  group_by(province) |>
  arrange(desc(metis_concentration), csd_id) |>
  slice_head(n = 5) |>
  ungroup() |>
  select(
    province,
    csd_name,
    region_type,
    total_identity_population,
    metis_population,
    metis_concentration
  )

kable(
  top_metis_concentration,
  digits = 1,
  caption = "Five CSDs with the highest Métis population concentrations by province, 2021")

