#Project: Data Cleaning and Data Management Coursework
#Script: Parameter_cleaning_grouping
#Description: This scripts load the IMPC_parameter_description.csv.
#             The missing values are replaced with NA. Duplicates are removed.
#             Parameters whose parameterId (stable ID) is not 15-20 characters long are removed.
#             Some cells are manually cleaned. These cells are identified using the commented code below
#             The values in the name and description columns are cleaned
#             The output is saved as Disease_information_cleaned.csv
#             The output is saved into 6 files based on the parameter groups.
#Author: Jettarin Jintaketgam
# edited by: Charlie McGown
#Last update: 30/11/2026

#1. load library and data
library(dplyr)
library(readr)
IMPC_parameter_description <- read_csv("../../metadata/modified/IMPC_parameter_description.csv")
View(IMPC_parameter_description)
data <- IMPC_parameter_description

###Data Cleaning

#2. Remove duplicates
data_cleaned <- data%>%distinct(impc_parameter_orig_id, .keep_all = TRUE)
repeated_rows <- data[duplicated(data), ]

#3a. Change "" and "NA" to NA 
data_cleaned[data_cleaned == "" | data_cleaned == "NA" | data_cleaned == " "] <- NA

# 3b. valiadate the parameter stable ID, between 15 and 20

min_id_length <- 15
max_id_length <- 20

data_cleaned$parameterId <- trimws(data_cleaned$parameter_stable_id)
id_length <- nchar(data_cleaned$parameter_stable_id)
valid_id  <- !is.na(id_length) & id_length >= min_id_length & id_length <= max_id_length

data_cleaned <- data_cleaned[valid_id, ]


#4. Manual cleaning
data_cleaned$parameter_name[data_cleaned$parameter_name == " Na????????ve CD8+ T cells - % of live leukocytes (Panel A)"] <- "Naive CD8+ T cells - % of live leukocytes (Panel A)"
data_cleaned$parameter_name[data_cleaned$parameter_name == " Na??ve CD8+ T cells - % of CD8+ T cells"] <- "Naive CD8+ T cells - % of CD8+ T cells"

#5. Remove the extra spaces and typos
for (row in 1:nrow(data_cleaned)){
  value <- data_cleaned[row, "parameter_name"]
  value <- gsub("[^a-zA-Z0-9+-/% ]", "", value)
  value <- trimws(value)
  data_cleaned[row, "parameter_name"] <- value
}

for (row in 1:nrow(data_cleaned)){
  value <- data_cleaned[row, "parameter_description"]
  value <- gsub("_"," ", value)
  value <- gsub("[^a-zA-Z0-9+-/% ]", "", value)
  value <- trimws(value)
  data_cleaned[row, "parameter_description"] <- value
}

#Check which rows contain ? (typos)
# rowToRemove <- c()
# for (row in 1:nrow(data_cleaned)){
#   value <- data_cleaned[row, "name"]
#   if (grepl("?", value, fixed = TRUE)){
#     rowToRemove <- c(rowToRemove, row)
#   }
# }
# data_nameInvalid<- data_cleaned[rowToRemove, ]



#6. Save file
write.csv(data_cleaned,"../../results/grouping_parameters/IMPC_parameter_description_cleaned.csv",row.names = FALSE)

#7. Grouping parameters
parameter_group <- c("weight","brain","image","cd8","bone","kidney",
                     "heart","eye","lung","liver","skin","blood","glucose","hair")

groupAndSave <- function(keyword){
  data_group <- data_cleaned %>%
    filter(grepl(keyword, parameter_name, ignore.case = TRUE))
  fileName <- paste0("../../results/grouping_parameters/IMPC_parameter_description_", keyword, ".csv")
  write.csv(data_group, fileName, row.names = FALSE)
  print(paste(keyword, ":", nrow(data_group), "rows"))
}

for (keyword in parameter_group){
  groupAndSave(keyword)
}

