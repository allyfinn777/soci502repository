#Milestone 3 
#02-clean-data

#Missing population values are retained as NA.
# and are not replaced with zeros,
# missing data do not indicate absence
# of individuals reporting Metis identity.

#load packages
library(tidyverse)
library(here)

# CLEAN 2001 CENSUS

#load in raw 2001 census data
raw_metis_data_2001 <- read_csv(
  here("milestone_3_files", "raw_data", "raw_metis_data_2001.csv"),
  col_types = cols(.default = col_character()))

#select and rename 2001 census variables
clean_metis_data_2001 <- raw_metis_data_2001 |>
  select(
    province = PR_UID,
    csd_id = GeoUID,
    csd_name = `Region Name`,
    total_population = Population,
    total_identity_population = `v_CA01_717: Total population by Aboriginal and non-Aboriginal population`,
    indigenous_population = `v_CA01_718: Total Aboriginal identity population`,
    metis_population = `v_CA01_720: Métis single response`,
    non_indigenous_population = `v_CA01_724: Total non-Aboriginal population`,
    urban_region_id = CMA_UID)

#clean province names
clean_metis_data_2001 <- clean_metis_data_2001 |>
  mutate(
    province = case_when(
      province == "46" ~ "Manitoba",
      province == "47" ~ "Saskatchewan",
      province == "48" ~ "Alberta",
      TRUE ~ NA_character_))

#convert population variables to numeric
clean_metis_data_2001 <- clean_metis_data_2001 |>
  mutate(
    across(
      c(
        total_population,
        total_identity_population,
        indigenous_population,
        metis_population,
        non_indigenous_population),
      as.numeric))

#add census year
clean_metis_data_2001 <- clean_metis_data_2001 |>
  mutate(
    census_year = 2001L)
#print(clean_metis_data_2001)

# CLEAN 2006 CENSUS

#load in raw 2006 census data
raw_metis_data_2006 <- read_csv(
  here("milestone_3_files", "raw_data", "raw_metis_data_2006.csv"),
  col_types = cols(.default = col_character()))

#select and rename 2006 census variables
clean_metis_data_2006 <- raw_metis_data_2006 |>
  select(
    province = PR_UID,
    csd_id = GeoUID,
    csd_name = `Region Name`,
    total_population = Population,
    total_identity_population = `v_CA06_564: Total population by Aboriginal and non-Aboriginal identity population - 20% sample data`,
    indigenous_population = `v_CA06_565: Total Aboriginal identity population`,
    metis_population = `v_CA06_567: Métis single response`,
    non_indigenous_population = `v_CA06_571: Non-Aboriginal identity population`,
    urban_region_id = CMA_UID)

#clean province names
clean_metis_data_2006 <- clean_metis_data_2006 |>
  mutate(
    province = case_when(
      province == "46" ~ "Manitoba",
      province == "47" ~ "Saskatchewan",
      province == "48" ~ "Alberta",
      TRUE ~ NA_character_))

#convert population variables to numeric
clean_metis_data_2006 <- clean_metis_data_2006 |>
  mutate(
    across(
      c(
        total_population,
        total_identity_population,
        indigenous_population,
        metis_population,
        non_indigenous_population
      ),
      as.numeric))

#add census year
clean_metis_data_2006 <- clean_metis_data_2006 |>
  mutate(
    census_year = 2006L)

#clean community names
clean_metis_data_2006 <- clean_metis_data_2006 |>
  mutate(
    csd_name = str_remove(csd_name, " \\([A-Z]+\\)$"))
#print(clean_metis_data_2006)

# CLEAN 2011 NATIONAL HOUSEHOLD SURVEY

#load raw 2011 NHS data
raw_metis_data_2011 <- read_csv(
  here("milestone_3_files", "raw_data", "raw_metis_data_2011.csv"),
  col_types = cols(.default = col_character()))

#select and rename 2011 NHS variables
clean_metis_data_2011 <- raw_metis_data_2011 |>
  select(
    province = PR_UID,
    csd_id = GeoUID,
    csd_name = `Region Name`,
    total_population = Population,
    total_identity_population = `v_CA11N_1351: Total population in private households by Aboriginal identity`,
    indigenous_population = `v_CA11N_1354: Aboriginal identity`,
    metis_population = `v_CA11N_1360: Métis single identity`,
    non_indigenous_population = `v_CA11N_1372: Non-Aboriginal identity`,
    urban_region_id = CMA_UID)

#clean province names
clean_metis_data_2011 <- clean_metis_data_2011 |>
  mutate(
    province = case_when(
      province == "46" ~ "Manitoba",
      province == "47" ~ "Saskatchewan",
      province == "48" ~ "Alberta",
      TRUE ~ NA_character_))

#convert population variables to numeric
clean_metis_data_2011 <- clean_metis_data_2011 |>
  mutate(
    across(
      c(
        total_population,
        total_identity_population,
        indigenous_population,
        metis_population,
        non_indigenous_population
      ),
      as.numeric))

#add census year
clean_metis_data_2011 <- clean_metis_data_2011 |>
  mutate(
    census_year = 2011L)

#clean community names
clean_metis_data_2011 <- clean_metis_data_2011 |>
  mutate(
    csd_name = str_remove(csd_name, " \\([A-Z]+\\)$"))
#print(clean_metis_data_2011)

# CLEAN 2016 CENSUS DATA

#load raw 2016 Census data
raw_metis_data_2016 <- read_csv(
  here("milestone_3_files", "raw_data", "raw_metis_data_2016.csv"),
  col_types = cols(.default = col_character()))

#select and rename 2016 Census variables
clean_metis_data_2016 <- raw_metis_data_2016 |>
  select(
    province = PR_UID,
    csd_id = GeoUID,
    csd_name = `Region Name`,
    total_population = Population,
    total_identity_population = `v_CA16_3852: Total - Aboriginal identity for the population in private households - 25% sample data`,
    indigenous_population = `v_CA16_3855: Aboriginal identity`,
    metis_population = `v_CA16_3864: Métis`,
    non_indigenous_population = `v_CA16_3876: Non-Aboriginal identity`,
    urban_region_id = CMA_UID)

#clean province names
clean_metis_data_2016 <- clean_metis_data_2016 |>
  mutate(
    province = case_when(
      province == "46" ~ "Manitoba",
      province == "47" ~ "Saskatchewan",
      province == "48" ~ "Alberta",
      TRUE ~ NA_character_))

#clean community names
clean_metis_data_2016 <- clean_metis_data_2016 |>
  mutate(
    csd_name = str_remove(csd_name, " \\([A-Z]+\\)$"))

#convert population variables to numeric
clean_metis_data_2016 <- clean_metis_data_2016 |>
  mutate(
    across(
      c(
        total_population,
        total_identity_population,
        indigenous_population,
        metis_population,
        non_indigenous_population
      ),
      as.numeric))

#add Census year
clean_metis_data_2016 <- clean_metis_data_2016 |>
  mutate(
    census_year = 2016L)
#print(clean_metis_data_2016)

# FINAL CLEANING 2021 CENSUS DATA

#load it in 
raw_metis_data_2021 <- read_csv(
  here("milestone_3_files", "raw_data", "raw_metis_data_2021.csv"),
  col_types = cols(.default = col_character()))

#select and rename 2021 census variables
clean_metis_data_2021 <- raw_metis_data_2021 |>
  select(
    province = PR_UID,
    csd_id = GeoUID,
    csd_name = `Region Name`,
    total_population = Population,
    total_identity_population = `v_CA21_4201: Total - Indigenous identity for the population in private households`,
    indigenous_population = `v_CA21_4204: Indigenous identity`,
    metis_population = `v_CA21_4213: Métis`,
    non_indigenous_population = `v_CA21_4225: Non-Indigenous identity`,
    urban_region_id = CMA_UID)

#clean province names
clean_metis_data_2021 <- clean_metis_data_2021 |>
  mutate(
    province = case_when(
      province == "46" ~ "Manitoba",
      province == "47" ~ "Saskatchewan",
      province == "48" ~ "Alberta",
      TRUE ~ NA_character_))

#clean community names
clean_metis_data_2021 <- clean_metis_data_2021 |>
  mutate(
    csd_name = str_remove(csd_name, " \\([A-Z]+\\)$"))

#convert population variables to numeric
clean_metis_data_2021 <- clean_metis_data_2021 |>
  mutate(
    across(
      c(
        total_population,
        total_identity_population,
        indigenous_population,
        metis_population,
        non_indigenous_population
      ),
      as.numeric))

#add census year
clean_metis_data_2021 <- clean_metis_data_2021 |>
  mutate(
    census_year = 2021L)
#print(clean_metis_data_2021)

#COMBINE ALL CLEAN DATASETS

clean_metis_data <- bind_rows(
  clean_metis_data_2001,
  clean_metis_data_2006,
  clean_metis_data_2011,
  clean_metis_data_2016,
  clean_metis_data_2021)

#reorder variables
clean_metis_data <- clean_metis_data |>
  select(
    census_year,
    province,
    csd_id,
    csd_name,
    total_population,
    total_identity_population,
    indigenous_population,
    metis_population,
    non_indigenous_population,
    urban_region_id) |>
  arrange(census_year, province, csd_id)

#CSD names are not necessarily unique,
# Thompson appears twice per census year
# 4603058 (Rural Municipality of Thompson) and
# 4622026 (City of Thompson)
# both are retained, both are distinct 

#SAVE CLEAN DATA

#create clean data folder if it does not exist
dir.create(
  here("milestone_3_files", "clean_data"),
  recursive = TRUE,
  showWarnings = FALSE)

#save combined clean data
write_csv(
  clean_metis_data,
  here(
    "milestone_3_files",
    "clean_data",
    "clean_metis_data.csv"))
