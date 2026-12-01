#Project: Data Cleaning and Data Management Coursework
#Script: Disease cleaning
#Description: This scripts load the Disease_information.csv.
#             The first 17 rows are removed as they describe the parameters in this file.
#             The missing values are replaced with NA
#             The values in the mouse_genotype_id from the same row are separated into multiple rows.
#             The output is saved as Disease_information_cleaned.csv
#Author: Jettarin Jintaketgam
#Last update: 19/11/2026

#1. load library and data
library(tidyr)
setwd(dirname(sys.frame(1)$ofile))
data <- read.csv("../../metadata/modified/Disease_information.csv")

#2. Remove the first 17 rows
data <- data[18:nrow(data),]
colnames(data) <- c("human_gene_symbol","human_gene_name","HGNC_id","DO_name","DO_id",
                    "mouse_genotype_id", "mouse_gene","mgi_mouse_gene_id")

#3. Change "" and "NA" to NA 
data[data == "" | data == "NA" | data == " "] <- NA

#4. Separate mouse_genotype_id
data_cleaned <- data %>%
  separate_longer_delim(mouse_genotype_id, delim = "|")

#5. save a file
write.csv(data_cleaned, "../../results/Disease_information_cleaned.csv", row.names = FALSE)
