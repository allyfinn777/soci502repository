#Milestone 3
#03-test-data

#load packages

library(tidyverse)
library(here)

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

# TEST 1: DATASET STRUCTURE

#check number of rows and columns
stopifnot(nrow(clean_metis_data) == 8384)
stopifnot(ncol(clean_metis_data) == 10)

#check for expected provinces
stopifnot(
  setequal(
    clean_metis_data$province,
    c("Manitoba", "Saskatchewan", "Alberta")))

#check for expected Census years
stopifnot(
  setequal(
    clean_metis_data$census_year,
    c(2001, 2006, 2011, 2016, 2021)))

# Check that no CSD identifiers are missing
stopifnot(!anyNA(clean_metis_data$csd_id))

#check for duplicate CSDs within each Census year
stopifnot(
  !anyDuplicated(
    clean_metis_data[c("census_year", "csd_id")]))

print("Test 1 passed!")

# TEST 2: POPULATION VALUES

#make sure population counts are non-negative
stopifnot(
  all(clean_metis_data$total_population >= 0, na.rm = TRUE),
  all(clean_metis_data$total_identity_population >= 0, na.rm = TRUE),
  all(clean_metis_data$indigenous_population >= 0, na.rm = TRUE),
  all(clean_metis_data$metis_population >= 0, na.rm = TRUE),
  all(clean_metis_data$non_indigenous_population >= 0, na.rm = TRUE))

#check that reported Métis population does not
#exceed the population covered by the identity question
stopifnot(
  all(
    clean_metis_data$metis_population <=
      clean_metis_data$total_identity_population,
    na.rm = TRUE))

print("Test 2 passed!")

# TEST 3: CONSISTENCY

#verify that reported metis population counts 
# remain unchanged during cleaning process
#tests check consistency rather than accuracy/completeness

#load raw Census datasets to compare with clean totals
raw_metis_data_2001 <- read_csv(
  here("milestone_3_files", "raw_data", "raw_metis_data_2001.csv"))

raw_metis_data_2006 <- read_csv(
  here("milestone_3_files", "raw_data", "raw_metis_data_2006.csv"))

raw_metis_data_2011 <- read_csv(
  here("milestone_3_files", "raw_data", "raw_metis_data_2011.csv"))

raw_metis_data_2016 <- read_csv(
  here("milestone_3_files", "raw_data", "raw_metis_data_2016.csv"))

raw_metis_data_2021 <- read_csv(
  here("milestone_3_files", "raw_data", "raw_metis_data_2021.csv"))

#calculate raw census-reported Metis population totals
#missing values are excluded from the calculation
raw_totals <- c(
  sum(raw_metis_data_2001$`v_CA01_720: Métis single response`, na.rm = TRUE),
  sum(raw_metis_data_2006$`v_CA06_567: Métis single response`, na.rm = TRUE),
  sum(raw_metis_data_2011$`v_CA11N_1360: Métis single identity`, na.rm = TRUE),
  sum(raw_metis_data_2016$`v_CA16_3864: Métis`, na.rm = TRUE),
  sum(raw_metis_data_2021$`v_CA21_4213: Métis`, na.rm = TRUE))

#calculate clean self-reported Metis population totals
#missing values are excluded from the calculation
clean_totals <- clean_metis_data |>
  group_by(census_year) |>
  summarise(
    total = sum(metis_population, na.rm = TRUE)
  ) |>
  arrange(census_year) |>
  pull(total)

#check that raw and clean totals match
stopifnot(
  length(raw_totals) == length(clean_totals),
  all(raw_totals == clean_totals))

print("Test 3 passed!")
print("Yay! All 3 tests are complete.")
