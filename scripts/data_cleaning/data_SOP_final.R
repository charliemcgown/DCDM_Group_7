#Project: Data Cleaning and Data Management Coursework
#Script: data_SOP

#Author: Charlie McGown, Jettarin Jintaketgam
#Last update: 23/11/2026

#Description: This script loads all data files and combine into one dataframe which
#             is saved as combined_raw.csv
#             The data are then cleaned and underwent the QC check
#             The output is saved as data_cleaned.csv
#             Every record that is removed (rejected file, missing value or failed QC)
#             is saved in data_failed.csv with the step and the reason it failed
#             The details of cleaning and QC steps are shown below

#Data cleaning steps
#1. Exclude files with unexpected dimension
#2. Combine all files into a single dataframe
#3. Remove rows with NA
#4. Clean the analysis_id
#5. Clean the gene_accession_id
#6. Clean the gene_symbol
#7. Clean the allele_symbol
#8. Clean the parameter_stable_id
#9. Clean the lacZ
#10.Clean the mouse_life_stage
#Data QC steps
#11. QC the p-value
#12. QC length
#13. QC allele_symbol
#14. QC strain_name
#15. QC mouse_life_stage
#16. QC lacz
#17. Remove duplicates

#Some modifications were added later after running the preliminary QC
#Such as Nodata -> No data

#After running all a separate QC checks, we identified one file that has misaligned data. 
#The file is an1062255200. We manually edited this file.  

#0. load library and data
library(dplyr)
library(stringr)
#setwd("~/OneDrive - King's College London/Msc Bioinformatics/data cleaning and management/group coursework/Group DCDM")
library(readr)
IMPC_SOP_2026_modified <- read_csv("Group7_RawData/IMPC_SOP_2026_modified.csv")
View(IMPC_SOP_2026_modified)
sop<-IMPC_SOP_2026_modified

files <- list.files(
  path = "Group7_RawData/group7_data",
  pattern = "*.csv",
  full.names = TRUE,
  recursive = FALSE
)

counter <- 0
counter_pass <- 0
counter_fail <- 0
passed_files <- c()
failed_files <- c()
failed_file_reasons <- c()

#---------------------------------------------------------------
# Failed-record log
# Every record removed at any step is stored here with the step and the reason,
# then written to data_failed.csv at the end of the script.
#---------------------------------------------------------------
failed_log <- list()

# store rows in the log (all columns converted to text so different steps can be combined)
log_failed <- function(df, reason, step) {
  df <- as.data.frame(lapply(df, as.character), stringsAsFactors = FALSE, check.names = FALSE)
  df$qc_step <- step
  df$fail_reason <- reason
  failed_log[[length(failed_log) + 1]] <<- df
}

# log the rows flagged in 'bad' (TRUE = fail) with their reason, and return the remaining rows
# 'reason' is a vector with one entry per row of df
remove_rows <- function(df, bad, reason, step) {
  bad[is.na(bad)] <- TRUE   # an NA test result counts as a failure
  if (any(bad)) {
    log_failed(df[bad, , drop = FALSE], reason[bad], step)
  }
  df[!bad, , drop = FALSE]
}


# 1. loop to remove files with unexpected dimension
for (i in files) {
  counter <- counter + 1
  print(paste("file number", counter))
  file <- tryCatch(read.csv(i, header = FALSE), error = function(e) NULL)
  fail_reason <- NULL
  
  #Check the dimension (and that the file can be read at all)
  if (is.null(file)) {
    fail_reason <- "File could not be read"
  } else {
    fileDF <- as.data.frame(file)
    if (nrow(fileDF) != 20 || ncol(fileDF) != 2) {
      fail_reason <- paste0("Unexpected dimension: ", nrow(fileDF), " rows x ",
                            ncol(fileDF), " columns (expected 20 x 2)")
    }
  }
  
  if (!is.null(fail_reason)) {
    print(paste("Fail QC:", fail_reason))
    counter_fail <- counter_fail+1
    failed_files <- c(failed_files, i)
    failed_file_reasons <- c(failed_file_reasons, fail_reason)
  } else {
    counter_pass <- counter_pass+1
    passed_files <- c(passed_files, i)
  }
}

#Manual correction (an1011022163)
remove_file <- "Group7_RawData/group7_data/an1011022163.csv"
remove_index <- which(failed_files == remove_file)
failed_files <- failed_files[-remove_index]
failed_file_reasons <- failed_file_reasons[-remove_index]

# add the rejected files to the failed log
# (a rejected file cannot be split into columns reliably, so only the analysis_id,
#  taken from the file name, is recorded)
if (length(failed_files) > 0) {
  data_fileFailed <- data.frame(analysis_id = sub("\\.csv$", "", basename(failed_files)),
                                stringsAsFactors = FALSE)
  log_failed(data_fileFailed,
             paste0(failed_file_reasons, " [file: ", basename(failed_files), "]"),
             "1 file dimension")
}

#2.combine all files into a single dataframe
passed_data <- lapply(passed_files, function(x) {read.csv(x, header = FALSE)[, 2, drop = FALSE]})
combined_data <- bind_cols(passed_data)
row.names(combined_data) <- read.csv(passed_files[1], header = FALSE)[, 1]
colnames(combined_data) <- combined_data[20,]
combined_data <- t(combined_data)

write.csv(combined_data, "combined_raw.csv")

#Manual modifications
data <- as.data.frame(combined_data)
#insert an1011022163 into the data
file_an1011022163 <- read.csv("Group7_RawData/group7_data/an1011022163.csv",header = FALSE)
inserted_row <- data.frame(V1 = "lacz_liver", V2 = NA)
file_an1011022163 <- t(rbind(file_an1011022163[1:14, ],inserted_row,
                           file_an1011022163[15:nrow(file_an1011022163), ]))
colnames(file_an1011022163) <- file_an1011022163[1,]
data <- rbind(data, file_an1011022163[2,])
data <- data[order(data$analysis_id), ]

rownames(data) <- NULL   # analysis_id is already a column, so drop the duplicated row names
data$gene_accession_id[data$analysis_id == "an1062255200"] <- "MGI:1913746"
data$gene_symbol[data$analysis_id == "an1062255200"] <- "Ppdpf"
data$allele_symbol[data$analysis_id == "an1062255200"] <- "Ppdpf<tm1.1(KOMP)Mbp>"
data$strain_name[data$analysis_id == "an1062255200"] <- "C57BL/6NCrl"
data$lacz_blood[data$lacz_blood == "Nodata"] <- "No data"
data$gene_accession_id[data$gene_accession_id == "MGI99502"] <- "MGI:99502"
data$analysis_id[data$analysis_id == "7452827544"] <- "an7452827544"
data$mouse_life_stage[data$mouse_life_stage == "E12..5"] <- "E12.5"
data$mouse_life_stage[data$mouse_life_stage == "E15..5"] <- "E15.5"
data$mouse_life_stage[data$mouse_life_stage == "E9..5"] <- "E9.5"
data$mouse_life_stage[data$mouse_life_stage == "E1.2.5"] <- "E12.5"

#an7557275937 (Abca7) has a corrupted accession ID: "MGI:13516466666666666666"
#The MGI accession ID for Abca7 is MGI:1351646 (checked on informatics.jax.org);
#the corrupted value is this ID followed by extra repeated 6s.
#The fix only applies if the gene symbol is also Abca7.
print(table(data$gene_accession_id[tolower(trimws(data$gene_symbol)) == "abca7"]))  #check other Abca7 rows agree
data$gene_accession_id[data$analysis_id == "an7557275937" &
                         tolower(trimws(data$gene_symbol)) == "abca7"] <- "MGI:1351646"


#Replace "NA" with NA
data[data == "NA"] <- NA
data[data == ""] <- NA

#3. Remove rows with NA from every column except LacZ columns
lacz <- c("lacz_blood", "lacz_brain", "lacz_colon", "lacz_eye",
          "lacz_heart", "lacz_kidney", "lacz_liver", "lacz_lung",
          "lacz_skeletal_muscle", "lacz_skin", "lacz_vascular_system")
check_columns <- names(data)[!names(data) %in% lacz]
na_rows <- !complete.cases(data[, check_columns, drop = FALSE])
data_NA <- data[na_rows, ]
if (any(na_rows)) {
  # list which column(s) are missing for each removed row
  na_columns <- apply(is.na(data_NA[, check_columns, drop = FALSE]),1, 
                  function(r) paste(check_columns[r], collapse = ", "))
  log_failed(data_NA, paste0("Missing value in: ", na_columns), "3 missing value")
}
data_cleaned <- data[!na_rows, ]

#4. Clean the analysis_id
for (row in 1:nrow(data_cleaned)){
  value <- data_cleaned[row, "analysis_id"]
  value <- trimws(value)
  value <- gsub("[^a-zA-Z0-9]", "", value)
  data_cleaned[row, "analysis_id"] <- value
}

#5. Clean the gene_accession_id
for (row in 1:nrow(data_cleaned)){
  value <- data_cleaned[row, "gene_accession_id"]
  value <- trimws(value)
  value <- gsub("[^a-zA-Z0-9:]", "", value)
  data_cleaned[row, "gene_accession_id"] <- value
}

#6. Clean the gene_symbol
for (row in 1:nrow(data_cleaned)){
  value <- data_cleaned[row, "gene_symbol"]
  value <- tolower(value)
  value <- trimws(value)
  value <- gsub("[^a-zA-Z0-9]", "", value)
  value <- gsub("tm11", "tm1.1", value)
  value <- stringr::str_to_sentence(value)
  value <- gsub("(?<!G)rik", "Rik", value, perl = TRUE)
  data_cleaned[row, "gene_symbol"] <- value
}

projects <- c("KOMP","EUCOMM","NCOM","TIGM","NARL","IST12471H5")

#7. Clean the allele_symbol
for (row in 1:nrow(data_cleaned)){
  gene <- data_cleaned[row,"gene_symbol"]
  gene <- tolower(gene)
  value <- data_cleaned[row, "allele_symbol"]
  value <- tolower(value)
  value <- trimws(value)
  value <- gsub("[^a-zA-Z0-9]", "", value)
  value <- gsub("tm11", "tm1.1", value)
  #add < after the gene name
  if (startsWith(value, gene)) {
    value <- sub(paste0("^", gene),paste0(gene, "<"),value)}
  #add > at the end
  value <- paste0(value, ">")
  #capitalise the first letter
  value <- stringr::str_to_sentence(value)
  value <- gsub("(?<!G)rik", "Rik", value, perl = TRUE)
  #put project names in brackets
  value <- gsub(paste0("(", paste(projects, collapse = "|"), ")"),"(\\1)",value,ignore.case = TRUE,perl = TRUE)  #capitalise the letters in ()
  #capitalise letters in the bracket
  value <- str_replace_all(value, "\\((.*?)\\)", toupper)
  #capitalise the first letter after ()
  value <- str_replace_all(value, "\\)[a-zA-Z]", toupper)
  data_cleaned[row, "allele_symbol"] <- value
}

#8. Clean the parameter_stable_id
#select rows with M-G-P
data_MGP_hyphen <- data[grepl("-", substr(data$parameter_stable_id, 1, 5), fixed = TRUE) &
                          !grepl("^-", data$parameter_stable_id),
]
row_MGP_hyphen <- c()
for (row in 1:nrow(data_MGP_hyphen)){
  value <- data_MGP_hyphen[row, "parameter_stable_id"]
  value <- trimws(value)
  value <- gsub("[^a-zA-Z0-9]", "", value)
  value <- toupper(value)
  if (grepl("^MGP",value)){
    row_MGP_hyphen <- c(row_MGP_hyphen, row)
  }
}
data_MGP_selected <- data_MGP_hyphen[row_MGP_hyphen, ]

for (row in 1:nrow(data_cleaned)){
  value <- data_cleaned[row, "parameter_stable_id"]
  value <- trimws(value)
  value <- gsub("[^a-zA-Z0-9]", "", value)
  value <- toupper(value)
  value <- sub("^(.+)(.{3})(.{3})(.{3})$", "\\1_\\2_\\3_\\4", value)
  # Replace the first part if analysis_id matches (M-G-P)
  if (data_cleaned[row, "analysis_id"] %in% data_MGP_selected$analysis_id) {
    value <- sub("^[^_]+", "M-G-P", value)
  }
  data_cleaned[row, "parameter_stable_id"] <- value
}

#9. Clean the lacZ
lacz <- c("lacz_blood", "lacz_brain", "lacz_colon", "lacz_eye",
          "lacz_heart", "lacz_kidney", "lacz_liver", "lacz_lung",
          "lacz_skeletal_muscle", "lacz_skin", "lacz_vascular_system")
for (col in lacz){
  column <- match(col, colnames(data_cleaned))
  for (row in 1:nrow(data_cleaned)){
    value <- data_cleaned[row, column]
    if (is.na(value)) next
    value <- tolower(value)
    value <- trimws(value)
    value <- gsub("[^a-zA-Z0-9 ]", "", value)
    value <- stringr::str_to_sentence(value)
    if (value == "Imageonly"){
      value <- "ImageOnly"
    }
    # catches any spelling/case variant of "Nodata" (e.g. NoData, NODATA, "Nodata ")
    # now that the value has been standardised
    if (value == "Nodata"){
      value <- "No data"
    }
    data_cleaned[row, column] <- value
  }
}

#10. clean the mouse_life_stage
for (row in 1:nrow(data_cleaned)){
  value <- data_cleaned[row, "mouse_life_stage"]
  value <- tolower(value)
  value <- trimws(value)
  if (grepl("[0-9]", value)) {
    value <- gsub("[^a-zA-Z0-9. ]", "", value)
  } else {
    value <- gsub("[^a-zA-Z0-9 ]", "", value)
  }
  value <- stringr::str_to_sentence(value)
  data_cleaned[row, "mouse_life_stage"] <- value
}

#---------------------------------------------------------------
# QC steps 11-17
# Each step checks EVERY row (no break), records why a row failed,
# moves it to the failed log and keeps the rest in data_cleaned
#---------------------------------------------------------------

#11. QC the p-value
data_cleaned$p_value <- as.numeric(data_cleaned$p_value)
bad <- is.na(data_cleaned$p_value) | data_cleaned$p_value < 0 | data_cleaned$p_value > 1
reason <- paste0("p_value = ", data_cleaned$p_value, " (must be a number between 0 and 1)")
data_cleaned <- remove_rows(data_cleaned, bad, reason, "11 p-value")


#12. QC length

fields <- c("analysis_id","gene_accession_id","gene_symbol",
            "strain_name","parameter_stable_id",
            "parameter_name","allele_symbol")
bad <- rep(FALSE, nrow(data_cleaned))
reason <- rep("", nrow(data_cleaned))
for (field in fields){
  sop_row <- match(field, sop$dataField)
  # use $ (not [row, col]) so this also works if sop was loaded as a tibble (read_csv)
  min_len <- as.numeric(sop$minValue[sop_row])
  max_len <- as.numeric(sop$maxValue[sop_row])
  len <- nchar(data_cleaned[[field]])
  field_bad <- len < min_len | len > max_len
  field_bad[is.na(field_bad)] <- TRUE
  # a row can fail in several fields, so add to its reason
  reason[field_bad] <- paste0(reason[field_bad], field, " length ", len[field_bad],
                              " (SOP allows ", min_len, "-", max_len, "); ")
  bad <- bad | field_bad
}
data_cleaned <- remove_rows(data_cleaned, bad, reason, "12 length")

labs <- c("Mbp", "Wtsi", "Vlcg", "Hmgu", "Wtsi", "Cmhd", "Mfgc" ,"Tigm","J","")

#13. QC allele_symbol
allele <- data_cleaned$allele_symbol
reason <- rep("", nrow(data_cleaned))

#13a. text before "<" must match the gene_symbol
gene_part <- sub("<.*", "", allele)
reason[gene_part != data_cleaned$gene_symbol] <-
  "allele_symbol does not start with the gene_symbol"

#13b. project in brackets must be a known project
project <- str_extract(allele, "(?<=\\()[A-Z]+(?=\\))")
i <- reason == "" & !(project %in% projects)
reason[i] <- paste0("allele_symbol project '", project[i], "' not in the list of projects")

#13c. lab code after the brackets must be a known lab
lab <- sub(".*\\)([^>]*)>.*", "\\1", allele)
i <- reason == "" & !(lab %in% labs)
reason[i] <- paste0("allele_symbol lab '", lab[i], "' not in the list of labs")

data_cleaned <- remove_rows(data_cleaned, reason != "", reason, "13 allele_symbol")


#14. QC "strain_name"
mouse_strain <- c("B6Brd;B6Dnk;B6N-Tyr<c-Brd>","C57BL/6Brd-Tyr<c-Brd>","C57BL/6Dnk",
                  "C57BL/6JTyr;C57BL/6N","C57BL/6N","C57BL/6NCrl","C57BL/6NJ",
                  "C57BL/6NTac","C57BL/6NTacDen")
bad <- !(data_cleaned$strain_name %in% mouse_strain)
reason <- paste0("strain_name '", data_cleaned$strain_name, "' is not in the SOP list")
data_cleaned <- remove_rows(data_cleaned, bad, reason, "14 strain_name")


#15. QC mouse_life_stage
mouse_stage <- c("E12.5", "E15.5", "E18.5", "E9.5", 
                 "Early adult", "Late adult", "Middle aged adult")
bad <- !(data_cleaned$mouse_life_stage %in% mouse_stage)
reason <- paste0("mouse_life_stage '", data_cleaned$mouse_life_stage, "' is not in the SOP list")
data_cleaned <- remove_rows(data_cleaned, bad, reason, "15 mouse_life_stage")


#16. QC lacz
lacz_exp <- c("No data", "Ambiguous", "Expression", "ImageOnly", 
              "No expression", "Tissue not available", NA)
bad <- rep(FALSE, nrow(data_cleaned))
reason <- rep("", nrow(data_cleaned))
for (field in lacz){
  field_bad <- !(data_cleaned[[field]] %in% lacz_exp)
  # a row can fail in several lacz columns, so add to its reason
  reason[field_bad] <- paste0(reason[field_bad], field, " = '",
                              data_cleaned[[field]][field_bad], "' is not an allowed value; ")
  bad <- bad | field_bad
}
data_cleaned <- remove_rows(data_cleaned, bad, reason, "16 lacZ")

#Add QC column to indicate whether a row passes the QC
#only NAs in lacz columns are kept for further downstream analysis
data_cleaned$QC <- "Yes"
for (field in lacz){
  sop_row <- match(field, sop$dataField)
  for (row in 1:nrow(data_cleaned)){
    value <- data_cleaned[row, field]
    if (is.na(value)){
      data_cleaned[row, "QC"] <- "No"
    }
  }
}

#17. Remove duplicates (keeps the first row for each analysis_id)
bad <- duplicated(data_cleaned$analysis_id)
reason <- rep("", nrow(data_cleaned))
for (r in which(bad)) {
  first <- match(data_cleaned$analysis_id[r], data_cleaned$analysis_id)
  differs <- names(data_cleaned)[as.character(unlist(data_cleaned[r, ])) !=
                                   as.character(unlist(data_cleaned[first, ]))]
  if (length(differs) == 0) {
    reason[r] <- "Duplicate analysis_id (identical to the row that was kept)"
  } else {
    reason[r] <- paste0("Duplicate analysis_id (differs from the row that was kept in: ",
                        paste(differs, collapse = ", "), ")")
  }
}
data_cleaned <- remove_rows(data_cleaned, bad, reason, "17 duplicate")

#Manually edit gene names that contain "-"
data_cleaned$gene_symbol[data_cleaned$gene_accession_id == "MGI:1913848"] <- 	"Pphln1-ps1"
data_cleaned$allele_symbol[data_cleaned$gene_accession_id == "MGI:1913848"] <- 	"Pphln1-ps1<tm1a(EUCOMM)Wtsi>"
data_cleaned$gene_symbol[data_cleaned$gene_accession_id == "MGI:1925164"] <- 	"Krtap17-1"
data_cleaned$allele_symbol[data_cleaned$gene_accession_id == "MGI:1925164"] <- 	"Krtap17-1<tm1.1(KOMP)Vlcg>"
data_cleaned$gene_symbol[data_cleaned$gene_accession_id == "MGI:96025"] <- 	"Hbb-bh2"
data_cleaned$allele_symbol[data_cleaned$gene_accession_id == "MGI:96025"] <- 	"Hbb-bh2<tm1b(EUCOMM)Hmgu>"
data_cleaned$gene_symbol[data_cleaned$gene_accession_id == "MGI:95929"] <- 	"H2-Q10"
data_cleaned$allele_symbol[data_cleaned$gene_accession_id == "MGI:95929"] <- 	"H2-Q10<tm1.1(KOMP)Mbp>"
data_cleaned$gene_symbol[data_cleaned$gene_accession_id == "MGI:95917"] <- 	"H2-M5"
data_cleaned$allele_symbol[data_cleaned$gene_accession_id == "MGI:95917"] <- 	"H2-M5<tm1(KOMP)Wtsi>"

write.csv(data_cleaned, "data_cleaned.csv", row.names = FALSE)

#---------------------------------------------------------------
# Failed records: rejected files, missing values and every QC failure
# qc_step and fail_reason are the first columns
#---------------------------------------------------------------
if (length(failed_log) > 0) {
  data_failed <- bind_rows(failed_log) %>%
    relocate(analysis_id, qc_step, fail_reason)
  write.csv(data_failed, "data_failed.csv", row.names = FALSE)
  print(table(data_failed$qc_step))   # number of failures at each step
} else {
  data_failed <- data.frame()
  print("No records failed")
}

#Check that every input file is accounted for (each file = one record)
#files in = rows in data_cleaned + rows in data_failed
print(paste("Input files:", length(files),
            "| cleaned:", nrow(data_cleaned),
            "| failed:", nrow(data_failed)))
if (length(files) != nrow(data_cleaned) + nrow(data_failed)) {
  warning("Counts do not add up - some records are unaccounted for")
}

# 27919 original files
# 26401 cleaned files
# 1518 failed files

#  1 file dimension       11 p-value    13 allele_symbol   14 strain_name      
#        1                1                2                1           
#   17 duplicate  3 missing value
#      71             1442