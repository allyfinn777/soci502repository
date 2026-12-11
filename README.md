# soci502repository Final Project
## Métis Urbanization across the Prairie Provinces?

**Author:** Ally Finnerty

**Course:** SOCI502: Quantitative Research Design and
Techniques at the University of British Columbia.

This data story explores changes in geographic distribution of 
census-reported Métis across the prairie provinces: Manitoba, 
Saskatchewan and Alberta from 2016-2021 census data.
The analysis begins critically examines increasing urban trends 
and local population concentration with a reflection on the 
limitations of census-reported Métis identity to accurately measure
demographics of the Métis Nation. 

## Repository structure:
- milestone_1_files (beginning of my project)
- milestone_2_files (data acquision, cleaning, tests, EDA)
- milestone_3_files (updated, most recent cleaning, tests, EDA)
- README.md
- final-datastory.qmd
- soci502repository.Rproj

### Steps to reproduce the analysis:

01) Clone or download the GitHub repository to keep the original
file structure.
02) Open the R project in Rstudio from the new file. 
03) Install the required R packages.
04) Open `final-datastory.qmd`.
05) Render the quarto document, view each script as needed. 

### Contents:
**Final Datastory file structure**
- `milestone_3_files/` 
  - `raw_data/`
  - `clean_data/`
  - `01-acquire-data.R`
  - `02-clean-data.R`
  - `03-test-data.R`
  - `04-EDA.R`
  - `05-final-EDA.R`
  - `references.bib`
- `final-datastory.qmd`
  
*Reader can ignore milestone_1_files and milestone_2_files,* 
*which show the development of the project over the course.*

## Data sources:
Statistics Canada's Census of population 2001; 2006; 2016; 2021
and National Household Survey in 2011.

*Original census data are provided as CSV files,*
*CensusMapper API key is not required to reproduce this analysis.*

## Software and packages:
- R and Rstudio applications
- Quarto (for reproducible reports)
- Git and Github (for version control)
- LaTex or TinyTeX for PDF rendering

## Required R packages:
- `tidyverse` (for data cleaning and manipulation)
- `cancensus` (to access census data)
- `knitr` (for creating tables)
- `ggplot1` (for data visualization)
- `here` (for reproducible file paths)
- `knitr` (code/outputs into reproducible documents)
- `scales` (for formatting)
