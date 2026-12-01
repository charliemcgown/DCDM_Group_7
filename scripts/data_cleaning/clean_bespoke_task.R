# load data 
library(readr)
bespokeTask_hml <- read_csv("../../metadata/modified/bespokeTask_hml.csv")
View(bespokeTask_hml)


# In the future the collaborator intends to knockout the genes mentioned in the file ‘bespokeTask_hml.txt’ 
# but is unsure if the genes are currently in the dataset.  
# Regardless of the overlap the collaborator requires some extra information on the homology of these genes.  
# As long as there is a mouse  Ensembl ID and at least one homology match, the entry should be stored in the database.  
# Note, more data in this format for other species, will be added into the database in the future.  
# Note there maybe formatting issues.  Please ensure all the data and its relevant relationships are incorporated in the database, 
# however, if there is a valid reason all the data cannot be incorporated please state this in your report.  
# The database structure must be present for future use.

# looking at bespoke task file
str(bespokeTask_hml)
head(bespokeTask_hml)
colnames(bespokeTask_hml)

# confirm there is a mouse Ensembl ID
sapply(bespokeTask_hml, function(x) sum(is.na(x)))
# they all have a "Gene stable ID" which is the same as mouse Ensembl ID

library(dplyr)
library(stringr)

#copy data so original stays untouched
# there is at least one homology match
hml_cleaned <- bespokeTask_hml %>%
  mutate(
    has_mouse_id = !is.na(`Gene stable ID`) & str_detect(`Gene stable ID`, "^ENSMUSG[0-9]{11}$"),
    has_human_id = !is.na(`Human gene stable ID`),
    has_chimp_id = !is.na(`Chimpanzee gene stable ID`),
    keep         = has_mouse_id & (has_human_id | has_chimp_id)
  )

# Summary
table(hml_cleaned$has_human_id, hml_cleaned$has_chimp_id,
      dnn = c("has_human", "has_chimp"))  # both / one / neither
table(hml_cleaned$keep)             # kept vs rejected
sum(!hml_cleaned$has_mouse_id)                # invalid mouse IDs

# split into rows to store and rows to report on
hml_valid    <- filter(hml_cleaned, keep)
hml_rejected <- filter(hml_cleaned, !keep)

# is there any formatting issues?

# Duplicate checks
sum(duplicated(hml_cleaned$`Gene stable ID`))

# How many unique mouse genes - 78334
n_distinct(hml_cleaned$`Gene stable ID`)
# how many rows vs total rows
nrow(hml_cleaned)

sum(duplicated(hml_cleaned %>% select(1:12)))
# 0 fully identical rows, so no exact duplicates to remove

# How many repeats of the same mouse-human or mouse-chimp pair?
sum(duplicated(hml_cleaned[, c("Gene stable ID", "Human gene stable ID")]) &
      !is.na(hml_cleaned$`Human gene stable ID`))
# 49421 mouse-human pairs
sum(duplicated(hml_cleaned[, c("Gene stable ID", "Chimpanzee gene stable ID")]) &
      !is.na(hml_cleaned$`Chimpanzee gene stable ID`))
# 48092 mouse-chimp pairs

#wide file repeated every human-chimp ortholog combination for each mouse gene
# structural issue solved by long format
# storing one row per mouse-homolog pair removes that redundancy, 
# keeps each fact in the database only once, 
# and lets new species be added later as extra rows instead of new columns.

human_long <- hml_cleaned %>%
  filter(has_mouse_id, has_human_id) %>%
  transmute(
    mouse_ensembl_id = `Gene stable ID`,
    mouse_gene_name  = `Gene name`,
    species          = "Human",
    homolog_id       = `Human gene stable ID`,
    homolog_name     = `Human gene name`,
    last_common_ancestor = `Last common ancestor with Human`,
    homology_type    = `Human homology type`,
    percent_identity = `%id. target Human gene identical to query gene`
  ) %>%
  distinct()

chimp_long <- hml_cleaned %>%
  filter(has_mouse_id, has_chimp_id) %>%
  transmute(
    mouse_ensembl_id = `Gene stable ID`,
    mouse_gene_name  = `Gene name`,
    species          = "Chimpanzee",
    homolog_id       = `Chimpanzee gene stable ID`,
    homolog_name     = `Chimpanzee gene name`,
    last_common_ancestor = `Last common ancestor with Chimpanzee`,
    homology_type    = `Chimpanzee homology type`,
    percent_identity = `%id. target Chimpanzee gene identical to query gene`
  ) %>%
  distinct()

homology_long <- bind_rows(human_long, chimp_long)

# Checks
nrow(human_long); nrow(chimp_long); nrow(homology_long)

# Each mouse-homolog pair should now appear exactly once
sum(duplicated(homology_long[, c("mouse_ensembl_id", "species", "homolog_id")]))

# Each mouse ID should map to one gene name
hml_cleaned %>%
  group_by(`Gene stable ID`) %>%
  summarise(n_names = n_distinct(`Gene name`, na.rm = TRUE)) %>%
  filter(n_names > 1) %>%
  nrow()
# 0 mouse IDs with more than one gene name: each mouse ID maps to one name, 
#so the gene table can use the mouse ID as a primary key with no conflicts.

# when imputting into database, homolog_name must allow NULL

# data that cannot be incoporated??
# genes with no human or chimp match


# 51,881 homology rows (25,439 human + 26,442 chimp):
# this is down from 132,977 wide rows. 
# It is the number of distinct, valid mouse-homolog pairs, 


# The brief says the collaborator is unsure whether these genes are in the dataset. 
# a simple overlap check would cover this

#load data
library(readr)
data_cleaned <- read_csv("data_cleaned.csv")
View(data_cleaned)

colnames(data_cleaned)
head(data_cleaned$gene_accession_id)
head(data_cleaned$gene_symbol)


head(homology_long$mouse_gene_name)

# gene symbol and mouse gene name in the two databases should be the same?

# have to get rid of symbols and make in same format to compare
# clean homology long dataset format

clean_symbol <- function(x) {
  x %>% str_to_lower() %>% str_trim() %>%
    str_replace_all("[^a-zA-Z0-9]", "") %>% str_to_sentence()
}

head(clean_symbol(homology_long$mouse_gene_name))   # "Mtnd1" "Mtnd2" "Mtco1" ...
head(unique(data_cleaned$gene_symbol))              # "Dbn1" "Mms22l" ...

gene_overlap <- homology_long %>%
  distinct(mouse_ensembl_id, mouse_gene_name) %>%
  mutate(gene_clean = clean_symbol(mouse_gene_name),
         in_dataset = !is.na(gene_clean) & gene_clean %in% unique(data_cleaned$gene_symbol))

table(gene_overlap$in_dataset)


# Of the 20,805 mouse genes in your final homology data,
# 2,742 are in the main dataset and 18,063 are not.



# export as csv
write_csv(homology_long, "../../results/bespoke_task/bespoke_homology_long_unique.csv") # one row per unique mouse-homolog pair (51,881 rows)

# Genes dropped because they have no homology match 
rejected_genes <- hml_cleaned %>%
  group_by(`Gene stable ID`) %>%
  filter(!any(keep)) %>%
  distinct(`Gene stable ID`, `Gene name`)
write_csv(rejected_genes, "../../results/bespoke_task/bespoke_rejected_genes.csv")

# Genes that match the cleaned data
genes_matched <- gene_overlap %>% filter(in_dataset)
write_csv(genes_matched, "../../results/bespoke_task/bespoke_genes_matched.csv")

# Genes that do not match the cleaned data
genes_not_matched <- gene_overlap %>%
  filter(!in_dataset) %>%
  mutate(reason = if_else(is.na(mouse_gene_name),
                          "No gene name, cannot match by symbol",
                          "Named, not found in dataset"))
write_csv(genes_not_matched, "../../results/bespoke_task/bespoke_genes_not_matched.csv")

# bespoke_homology_long_unique - has a homology match
# bespoke_rejected_genes - doesnt have a homology match

# gene overlap - homology match and matches gene in cleaned data 
# export as csv - homology match but doesnt match gene in cleaned data
