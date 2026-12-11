#Milestone 3
#01-acquire-data

#NOTE: Metis population refers to the census-reported
# single-response Metis identity category 
# This data does not measure Metis Nation citizenship
# Multiple Indigenous identity not part of this analysis

#Load packages
library(cancensus)
library(tidyverse)
library(here)

# Create a raw data folder if it does not exist yet
dir.create(
  here("milestone_3_files", "raw_data"),
  recursive = TRUE,
  showWarnings = FALSE
)

#identify available census datasets
census_datasets <- list_census_datasets()
#View(census_datasets)

#define census datasets and years of interest
census_years <- c(2001, 2006, 2011, 2016, 2021)
selected_datasets <- c("CA01", "CA06", "CA11", "CA16", "CA21")

#select Prairie provinces
prairie_regions <- list(
  PR = c("46", "47", "48"))

# 2001 CENSUS

#identify available variables from 2001 CENSUS
vectors_2001 <- list_census_vectors("CA01") 

#search for Metis population variables
metis_vectors_2001 <- vectors_2001 |>
  filter(
    str_detect(
      label,
      regex("Métis|Metis", ignore_case = TRUE)))
#View(metis_vectors_2001)

#identify Indigenous and non-Indigenous identity variables
identity_vectors_2001 <- vectors_2001 |>
  filter(
    str_detect(
      label,
      regex("Aboriginal|Indigenous", ignore_case = TRUE)))
#View(identity_vectors_2001)

#verify 2001 Indigenous identity population vectors
vectors_2001 |>
  filter(
    str_detect(
      details,
      fixed("Total population by Aboriginal and non-Aboriginal population"))
  ) |>
  select(vector, label, details) |>
  print(n = Inf, width = Inf)

#select 2001 Census identity variables
selected_vectors_2001 <- c(
  total_identity_population = "v_CA01_717",
  indigenous_population = "v_CA01_718",
  metis_population = "v_CA01_720",
  non_indigenous_population = "v_CA01_724")

# 2006 CENSUS

#identify available variables from the 2006 Census
vectors_2006 <- list_census_vectors("CA06")

#identify Indigenous identity variables
identity_vectors_2006 <- vectors_2006 |>
  filter(
    str_detect(
      details,
      regex("Aboriginal identity|Indigenous identity",
            ignore_case = TRUE)))

# Display vector IDs and labels
identity_vectors_2006 |>
  select(vector, label) |>
  print(n = Inf, width = Inf)

#select 2006 Census identity variables
selected_vectors_2006 <- c(
  total_identity_population = "v_CA06_564",
  indigenous_population = "v_CA06_565",
  metis_population = "v_CA06_567",
  non_indigenous_population = "v_CA06_571")

# 2011 CENSUS

# note: 2011 National Household Survey (NHS) was voluntary
# unlike mandatory long-form census in other years, this may affect results 
# particularily in rural communities.
# comparisons across years should therefore be interpreted with caution.

vectors_2011 <- list_census_vectors("CA11")

#identify Indigenous identity population variables
identity_vectors_2011 <- vectors_2011 |>
  filter(
    str_detect(
      details,
      regex("Aboriginal identity|Indigenous identity",
            ignore_case = TRUE)
    ),
    type == "Total")

#display vector IDs and labels
identity_vectors_2011 |>
  select(vector, type, label) |>
  print(n = Inf, width = Inf)

# Select 2011 National household survey identity variables
selected_vectors_2011 <- c(
  total_identity_population = "v_CA11N_1351",
  indigenous_population = "v_CA11N_1354",
  metis_population = "v_CA11N_1360",
  non_indigenous_population = "v_CA11N_1372")

# 2016 CENSUS

#identify available variables from the 2016 Census
vectors_2016 <- list_census_vectors("CA16")

#identify Indigenous identity population variables
identity_vectors_2016 <- vectors_2016 |>
  filter(
    str_detect(
      details,
      regex("Aboriginal identity|Indigenous identity",
            ignore_case = TRUE)
    ),
    type == "Total"
  )

#display vector IDs and labels
identity_vectors_2016 |>
  select(vector, type, label) |>
  print(n = Inf, width = Inf)

#select 2016 Census identity variables
selected_vectors_2016 <- c(
  total_identity_population = "v_CA16_3852",
  indigenous_population = "v_CA16_3855",
  metis_population = "v_CA16_3864",
  non_indigenous_population = "v_CA16_3876")

# 2021 CENSUS

#identify available variables from the 2021 Census
vectors_2021 <- list_census_vectors("CA21")

#identify Indigenous identity population variables
identity_vectors_2021 <- vectors_2021 |>
  filter(
    str_detect(
      details,
      fixed("Total - Indigenous identity for the population in private households")
    ),
    type == "Total"
  )

#display vector IDs and labels
identity_vectors_2021 |>
  select(vector, type, label) |>
  print(n = Inf, width = Inf)

#select 2021 Census identity variables
selected_vectors_2021 <- c(
  total_identity_population = "v_CA21_4201",
  indigenous_population = "v_CA21_4204",
  metis_population = "v_CA21_4213",
  non_indigenous_population = "v_CA21_4225")

#ACQUIRE census data at Census Subdivision (CSD) levels

# 2001 Census at CSD level
raw_metis_data_2001 <- get_census(
  dataset = "CA01",
  regions = prairie_regions,
  vectors = unname(selected_vectors_2001),
  level = "CSD"
)

# 2006 Census at CSD level
raw_metis_data_2006 <- get_census(
  dataset = "CA06",
  regions = prairie_regions,
  vectors = unname(selected_vectors_2006),
  level = "CSD"
)

# 2011 National Household Survey at CSD level
raw_metis_data_2011 <- get_census(
  dataset = "CA11",
  regions = prairie_regions,
  vectors = unname(selected_vectors_2011),
  level = "CSD"
)

# 2016 Census at CSD level
raw_metis_data_2016 <- get_census(
  dataset = "CA16",
  regions = prairie_regions,
  vectors = unname(selected_vectors_2016),
  level = "CSD"
)

# 2021 census at CSD level
raw_metis_data_2021 <- get_census(
  dataset = "CA21",
  regions = prairie_regions,
  vectors = unname(selected_vectors_2021),
  level = "CSD"
)

#SAVE RAW DATA as CSV files

# 2001
write_csv(
  raw_metis_data_2001,
  here("milestone_3_files", "raw_data", "raw_metis_data_2001.csv")
)

# 2006
write_csv(
  raw_metis_data_2006,
  here("milestone_3_files", "raw_data", "raw_metis_data_2006.csv")
)

# 2011
write_csv(
  raw_metis_data_2011,
  here("milestone_3_files", "raw_data", "raw_metis_data_2011.csv")
)

# 2016
write_csv(
  raw_metis_data_2016,
  here("milestone_3_files", "raw_data", "raw_metis_data_2016.csv")
)

# 2021 
write_csv(
  raw_metis_data_2021,
  here("milestone_3_files", "raw_data", "raw_metis_data_2021.csv")
)
