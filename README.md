# DCDM Group 7: IMPC Mouse Phenotyping Data Pipeline, Relational Database & RShiny Dashboard
Coursework for Data Cleaning and Data Management module

# Project Overview
This repository contains the reproducible data-cleaning pipeline, relational database schema and dump, SQL demonstration queries, and interactive RShiny dashboard developed for analysing International Mouse Phenotyping Consortium (IMPC) knockout data alongside supplementary gene–disease, cross-species homology, and parameter metadata.

The workflow standardises raw IMPC phenotype records and supplementary files against a revised Standard Operating Procedure (SOP), stores the curated outputs in a normalised MySQL database, and enables interactive exploration of gene knockout effects and phenotypic clusters via RShiny.

# Repository Structure

```text
DCDM_Group_7/
├── README.md
├── .gitignore
├── metadata/
│   ├── original/                              
│   │   ├── bespokeInstuctions_homology.txt
│   │   ├── bespokeTask_hml.txt
│   │   ├── Disease_information.txt
│   │   ├── group7_query_genes.csv
│   │   ├── IMPC_parameter_description.txt
│   │   ├── IMPC_procedure.txt
│   │   ├── IMPC_SOP_2026.csv
│   │   └── raw_data/                   
│   └── modified/                              
│       ├── bespokeTask_hml.csv
│       ├── Disease_information.csv
│       ├── IMPC_parameter_description.csv
│       ├── IMPC_procedure.csv
│       └── IMPC_SOP_2026_modified.csv
├── scripts/
│   ├── data_cleaning/                       
│   │   ├── clean_bespoke_task.R
│   │   ├── data_SOP_final.R
│   │   ├── Disease_cleaning.R
│   │   └── Parameter_cleaning_grouping.R
│   ├── MySQL/
│   │   └── database_script_group7.sql        
│   └── R_Shiny/
│       └── app_G7.R                          
└── results/
    ├── bespoke_task/                          # Outputs of the bespoke homology task
    │   ├── bespoke_genes_matched.csv
    │   ├── bespoke_genes_not_matched.csv
    │   ├── bespoke_homology_long_unique.csv
    │   └── bespoke_rejected_genes.csv
    ├── database/
    │   ├── dump_database7.sql               
    │   └── Group7DCDM schema.png            
    ├── grouping_parameters/                  
    ├── Disease_information_cleaned.csv       
    ├── IMPC_procedure_cleaned.csv             
    ├── combined_raw.csv                     
    ├── data_cleaned.csv                       
    ├── data_failed.csv                        
    └── R_shiny
```
    

# Software & Environment Versions
R: 4.6.1 (2026-06-24)

RStudio: 2026.10.0+233 and 2026.9.0+174

Data cleaning & manipulation: tidyverse (2.0.0), dplyr (1.2.1), tidyr (1.3.2), stringr (1.6.0), readr (2.2.0)

RShiny dashboard & visualisation: shiny (1.14.0), ggplot2 (4.0.3) and (4.0.4), dplyr (1.2.1), tidyr (1.3.2), pheatmap (1.0.13)

Full R shiny session information is available in [RShiny_sessionInfo.txt](scripts/R_shiny/RShiny_sessionInfo.txt).

Database Design: drawDB

Database Engine: MySQL 9.7.2

Database Client: DBeaver Community Edition 26.2.2

# Workflow Summary
## 1. Data Access & Governance
Raw IMPC data (27,919 .csv files) and supplementary files were accessed and egressed via KCL's Trusted Research Environment (TRE) (\\rds.er.kcl.ac.uk\<project_id>) following formal egress approval.

## 2. Primary IMPC Data Cleaning (scripts/data_cleaning/data_SOP_final.R)
Merges all 27,919 .csv files into a single unified phenotype table.
Corrects typographical errors, standardises character casing, trims whitespace, and strips non-standard characters.
Removes and logs rows with missing (NA) values in required fields, while permitting NA values in lacz_* annotation columns (flagged via a dedicated QC column).

Validates records against an updated SOP:
- analysis_id: length requirement adjusted from 15 to 12 characters.
- lacz_*: maximum character limit increased from 19 to 20 to accommodate "Tissue not available".
- strain_name: maximum character limit increased from 25 to 26.

Deduplicates analysis_id entries by retaining the first occurrence and logging whether discarded duplicates were identical or differed in specific columns.
Outputs data_cleaned.csv and a separate data_failed.csv recording the failure step and reason for every excluded record.

## 3. Supplementary File Curation (scripts/data_cleaning/)
Bespoke Homology Data (scripts/data_cleaning/clean_bespoke_task.R): Converted from .txt to .csv, filtered to retain entries with a valid mouse Ensembl ID and at least one human/chimpanzee homology match, reshaped from wide to long format to remove duplicate pairs, and cross-referenced against data_cleaned.csv by gene symbol.

Gene–Disease Links (scripts/data_cleaning/Disease_cleaning.R): Standardised missing values and split multi-value |-delimited mouse_genotype_id entries into atomic rows (1NF) for relational linking.

Parameter Descriptions & Grouping (scripts/data_cleaning/parameter_cleaning_grouping.R): Deduplicated records, standardised NA values, validated stable IDs (15–20 characters), corrected corrupted "Naive" strings, and partitioned parameters into 14 parameter group .csv files (3 collaborator-specified groups + 11 additional groups).

## 4. Relational Database (database/)
Designed a normalised, extensible schema in drawDB (database/Group7DCDM_schema.png) using linking tables to eliminate redundancy.

Built and populated the schema in MySQL 9.7.2 via DBeaver 26.2.2 (scripts/MySQL/database_script_group7.sql), exported the database dump (database/impc_database_dump.sql), and uploaded it to the HPC.

Demonstrated database functionality using scripts/MySQL/database_script_group7.sql to retrieve significant phenotype procedures, disease associations, and homology coverage for target genes.

## 5. Interactive RShiny Dashboard (results/R_Shiny)
Can load the app directly from dashboard link found in (results/R_Shiny).
Built directly from data_cleaned.csv (scripts/R_shiny/app_G7.R), providing three core views:

- Gene Knockout Explorer: Displays statistical phenotype scores across all tested phenotypes for a selected knockout mouse, highlighting significant traits.

- Phenotype Comparison View: Compares statistical scores across all knockout mouse lines for a selected phenotype.

- Phenotypic Clustering: Identifies clusters of genes exhibiting similar multi-phenotype profiles.



