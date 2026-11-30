

CREATE TABLE IF NOT EXISTS `genes` (
	`gene_accession_id` VARCHAR(11) NOT NULL,
	`gene_symbol` VARCHAR(20) NOT NULL,
	PRIMARY KEY(`gene_accession_id`),
	CONSTRAINT `genes_unique_0` UNIQUE (`gene_symbol`)
);

CREATE TABLE IF NOT EXISTS `alleles` (
	`allele_symbol` VARCHAR(60) NOT NULL,
	`gene_accession_id` VARCHAR(11) NOT NULL,
	PRIMARY KEY(`allele_symbol`)
);


CREATE TABLE IF NOT EXISTS `strains` (
	`strain_id` INTEGER NOT NULL AUTO_INCREMENT,
	`strain_name` VARCHAR(30) NOT NULL,
	PRIMARY KEY(`strain_id`),
	CONSTRAINT `strains_unique_0` UNIQUE (`strain_name`)
);


CREATE TABLE IF NOT EXISTS `life_stages` (
	`life_stage_id` INTEGER NOT NULL AUTO_INCREMENT,
	`life_stage_name` VARCHAR(20) NOT NULL,
	PRIMARY KEY(`life_stage_id`),
	CONSTRAINT `life_stages_unique_0` UNIQUE (`life_stage_name`)
);



CREATE TABLE IF NOT EXISTS `procedures` (
	`procedure_id` INTEGER NOT NULL AUTO_INCREMENT,
	`procedure_name` VARCHAR(100) NOT NULL,
	`procedure_description` TEXT,
	`is_mandatory` BOOLEAN NOT NULL,
	PRIMARY KEY(`procedure_id`)
);


CREATE TABLE IF NOT EXISTS `parameters` (
	`parameter_stable_id` VARCHAR(100) NOT NULL,
	`parameter_name` VARCHAR(255) NOT NULL,
	`parameter_description` TEXT,
	PRIMARY KEY(`parameter_stable_id`)
);


CREATE TABLE IF NOT EXISTS `parameter_procedures` (
	`impc_parameter_orig_id` INTEGER NOT NULL,
	`parameter_stable_id` VARCHAR(100) NOT NULL,
	`procedure_id` INTEGER NOT NULL,
	PRIMARY KEY(`impc_parameter_orig_id`)
);


CREATE TABLE IF NOT EXISTS `parameter_groups` (
	`group_id` INTEGER NOT NULL AUTO_INCREMENT,
	`group_name` VARCHAR(50) NOT NULL,
	PRIMARY KEY(`group_id`),
	CONSTRAINT `parameter_groups_unique_0` UNIQUE (`group_name`)
);


CREATE TABLE IF NOT EXISTS `parameter_group_members` (
	`parameter_stable_id` VARCHAR(100) NOT NULL,
	`group_id` INTEGER NOT NULL,
	PRIMARY KEY(`parameter_stable_id`, `group_id`)
);


CREATE TABLE IF NOT EXISTS `analyses` (
	`analysis_id` CHAR(12) NOT NULL,
	`allele_symbol` VARCHAR(60) NOT NULL,
	`parameter_stable_id` VARCHAR(100) NOT NULL,
	`strain_id` INTEGER NOT NULL,
	`life_stage_id` INTEGER NOT NULL,
	`p_value` DOUBLE NOT NULL,
	`passed_sop` BOOLEAN NOT NULL,
	PRIMARY KEY(`analysis_id`)
);


CREATE TABLE IF NOT EXISTS `tissues` (
	`tissue_id` INTEGER NOT NULL AUTO_INCREMENT,
	`tissue_name` VARCHAR(30) NOT NULL,
	PRIMARY KEY(`tissue_id`),
	CONSTRAINT `tissues_unique_0` UNIQUE (`tissue_name`)
);


CREATE TABLE IF NOT EXISTS `expression_statuses` (
	`status_id` INTEGER NOT NULL AUTO_INCREMENT,
	`status_name` VARCHAR(25) NOT NULL,
	PRIMARY KEY(`status_id`),
	CONSTRAINT `expression_statuses_unique_0` UNIQUE (`status_name`)
);


CREATE TABLE IF NOT EXISTS `lacz_expression` (
	`analysis_id` CHAR(12) NOT NULL,
	`tissue_id` INTEGER NOT NULL,
	`status_id` INTEGER NOT NULL,
	PRIMARY KEY(`analysis_id`, `tissue_id`)
);


CREATE TABLE IF NOT EXISTS `query_genes` (
	`gene_accession_id` VARCHAR(11) NOT NULL,
	PRIMARY KEY(`gene_accession_id`)
);


CREATE TABLE IF NOT EXISTS `human_genes` (
	`hgnc_id` VARCHAR(15) NOT NULL,
	`human_gene_symbol` VARCHAR(30) NOT NULL,
	`human_gene_name` VARCHAR(255),
	`gene_accession_id` VARCHAR(11) NOT NULL,
	PRIMARY KEY(`hgnc_id`),
	CONSTRAINT `human_genes_unique_0` UNIQUE (`gene_accession_id`)
);


CREATE TABLE IF NOT EXISTS `diseases` (
	`do_id` VARCHAR(20) NOT NULL,
	`do_term_name` VARCHAR(255) NOT NULL,
	PRIMARY KEY(`do_id`)
);


CREATE TABLE IF NOT EXISTS `gene_diseases` (
	`gene_disease_id` INTEGER NOT NULL AUTO_INCREMENT,
	`hgnc_id` VARCHAR(15) NOT NULL,
	`do_id` VARCHAR(20) NOT NULL,
	PRIMARY KEY(`gene_disease_id`),
	CONSTRAINT `gene_diseases_unique_0` UNIQUE (`hgnc_id`, `do_id`)
);


CREATE TABLE IF NOT EXISTS `disease_model_genotypes` (
	`gene_disease_id` INTEGER NOT NULL,
	`mgi_genotype_id` VARCHAR(15) NOT NULL,
	PRIMARY KEY(`gene_disease_id`, `mgi_genotype_id`)
);


CREATE TABLE IF NOT EXISTS `species` (
	`species_id` INTEGER NOT NULL AUTO_INCREMENT,
	`species_name` VARCHAR(60) NOT NULL,
	PRIMARY KEY(`species_id`),
	CONSTRAINT `species_unique_0` UNIQUE (`species_name`)
);


CREATE TABLE IF NOT EXISTS `homology_mouse_genes` (
	`mouse_ensembl_gene_id` VARCHAR(20) NOT NULL,
	`mouse_gene_name` VARCHAR(50),
	`gene_accession_id` VARCHAR(11),
	PRIMARY KEY(`mouse_ensembl_gene_id`)
);

CREATE TABLE IF NOT EXISTS `homologs` (
	`homolog_id` INTEGER NOT NULL AUTO_INCREMENT,
	`mouse_ensembl_gene_id` VARCHAR(20) NOT NULL,
	`species_id` INTEGER NOT NULL,
	`target_gene_stable_id` VARCHAR(25) NOT NULL,
	`target_gene_name` VARCHAR(50),
	`homology_type_id` INTEGER,
	`ancestor_id` INTEGER,
	`pct_target_identical_to_query` DECIMAL(7,4),
	PRIMARY KEY(`homolog_id`),
	CONSTRAINT `homologs_unique_0` UNIQUE (`mouse_ensembl_gene_id`, `species_id`, `target_gene_stable_id`)
);
CREATE TABLE IF NOT EXISTS `homology_types` (
	`homology_type_id` INTEGER NOT NULL AUTO_INCREMENT,
	`homology_type_name` VARCHAR(40) NOT NULL,
	PRIMARY KEY(`homology_type_id`),
	CONSTRAINT `homology_types_unique_0` UNIQUE (`homology_type_name`)
);

CREATE TABLE IF NOT EXISTS `common_ancestors` (
	`ancestor_id` INTEGER NOT NULL AUTO_INCREMENT,
	`ancestor_name` VARCHAR(50) NOT NULL,
	PRIMARY KEY(`ancestor_id`),
	CONSTRAINT `common_ancestors_unique_0` UNIQUE (`ancestor_name`)
);


ALTER TABLE `homologs`
ADD FOREIGN KEY(`homology_type_id`) REFERENCES `homology_types`(`homology_type_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `homologs`
ADD FOREIGN KEY(`ancestor_id`) REFERENCES `common_ancestors`(`ancestor_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `alleles`
ADD FOREIGN KEY(`gene_accession_id`) REFERENCES `genes`(`gene_accession_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `parameter_procedures`
ADD FOREIGN KEY(`parameter_stable_id`) REFERENCES `parameters`(`parameter_stable_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `parameter_procedures`
ADD FOREIGN KEY(`procedure_id`) REFERENCES `procedures`(`procedure_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `parameter_group_members`
ADD FOREIGN KEY(`parameter_stable_id`) REFERENCES `parameters`(`parameter_stable_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `parameter_group_members`
ADD FOREIGN KEY(`group_id`) REFERENCES `parameter_groups`(`group_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `analyses`
ADD FOREIGN KEY(`allele_symbol`) REFERENCES `alleles`(`allele_symbol`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `analyses`
ADD FOREIGN KEY(`parameter_stable_id`) REFERENCES `parameters`(`parameter_stable_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `analyses`
ADD FOREIGN KEY(`strain_id`) REFERENCES `strains`(`strain_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `analyses`
ADD FOREIGN KEY(`life_stage_id`) REFERENCES `life_stages`(`life_stage_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `lacz_expression`
ADD FOREIGN KEY(`analysis_id`) REFERENCES `analyses`(`analysis_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `lacz_expression`
ADD FOREIGN KEY(`tissue_id`) REFERENCES `tissues`(`tissue_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `lacz_expression`
ADD FOREIGN KEY(`status_id`) REFERENCES `expression_statuses`(`status_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `query_genes`
ADD FOREIGN KEY(`gene_accession_id`) REFERENCES `genes`(`gene_accession_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `human_genes`
ADD FOREIGN KEY(`gene_accession_id`) REFERENCES `genes`(`gene_accession_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `gene_diseases`
ADD FOREIGN KEY(`hgnc_id`) REFERENCES `human_genes`(`hgnc_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `gene_diseases`
ADD FOREIGN KEY(`do_id`) REFERENCES `diseases`(`do_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `disease_model_genotypes`
ADD FOREIGN KEY(`gene_disease_id`) REFERENCES `gene_diseases`(`gene_disease_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `homology_mouse_genes`
ADD FOREIGN KEY(`gene_accession_id`) REFERENCES `genes`(`gene_accession_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `homologs`
ADD FOREIGN KEY(`mouse_ensembl_gene_id`) REFERENCES `homology_mouse_genes`(`mouse_ensembl_gene_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE `homologs`
ADD FOREIGN KEY(`species_id`) REFERENCES `species`(`species_id`)
ON UPDATE NO ACTION ON DELETE NO ACTION;

CREATE TABLE disease_information (
    id INT auto_increment PRIMARY key,
    human_gene_symbol VARCHAR(20) NOT NULL,
    human_gene_name VARCHAR(150) NOT NULL,
    hgnc_id VARCHAR(20) NOT NULL,
    do_name VARCHAR(150) NOT NULL,
    do_id VARCHAR(20) NOT NULL,
    mouse_genotype_id VARCHAR(20) NULL,
    mouse_gene VARCHAR(20) NOT NULL,
    mgi_mouse_gene_id VARCHAR(20) NOT NULL
);

CREATE TABLE impc_parameter_description (
    id INT AUTO_INCREMENT PRIMARY KEY,
    impc_parameter_orig_id INT NOT NULL UNIQUE,
    parameter_name VARCHAR(100) NOT NULL,
    parameter_description TEXT,
    parameter_stable_id VARCHAR(100) NOT NULL
);

CREATE TABLE impc_procedure (    
impcParameterOrigId INTEGER       
NOT NULL PRIMARY KEY,    
name                   VARCHAR(100)  NOT NULL,    
description            TEXT NULL,    
isMandatory           SMALLINT      
NOT NULL CHECK (isMandatory IN (0, 1)));

CREATE TABLE impc_parameter_description_blood (
    source_row INT NOT NULL,
    impc_parameter_orig_id INT NOT NULL,
    parameter_name VARCHAR(150) NOT NULL,
    parameter_description TEXT NULL,
    parameter_stable_id VARCHAR(50) NOT NULL,
    parameterId VARCHAR(50) NOT NULL,
    PRIMARY KEY (impc_parameter_orig_id)
);

CREATE TABLE impc_parameter_description_bone (
    source_row INT NOT NULL,
    impc_parameter_orig_id INT NOT NULL,
    parameter_name VARCHAR(150) NOT NULL,
    parameter_description TEXT NULL,
    parameter_stable_id VARCHAR(50) NOT NULL,
    parameterId VARCHAR(50) NOT NULL,
    PRIMARY KEY (impc_parameter_orig_id)
);

CREATE TABLE impc_parameter_description_brain (
    source_row INT NOT NULL,
    impc_parameter_orig_id INT NOT NULL,
    parameter_name VARCHAR(150) NOT NULL,
    parameter_description TEXT NULL,
    parameter_stable_id VARCHAR(50) NOT NULL,
    parameterId VARCHAR(50) NOT NULL,
    PRIMARY KEY (impc_parameter_orig_id)
);

CREATE TABLE impc_parameter_description_cd8 (
    source_row INT NOT NULL,
    impc_parameter_orig_id INT NOT NULL,
    parameter_name VARCHAR(150) NOT NULL,
    parameter_description TEXT NULL,
    parameter_stable_id VARCHAR(50) NOT NULL,
    parameterId VARCHAR(50) NOT NULL,
    PRIMARY KEY (impc_parameter_orig_id)
);

CREATE TABLE impc_parameter_description_eye (
    source_row INT NOT NULL,
    impc_parameter_orig_id INT NOT NULL,
    parameter_name VARCHAR(150) NOT NULL,
    parameter_description TEXT NULL,
    parameter_stable_id VARCHAR(50) NOT NULL,
    parameterId VARCHAR(50) NOT NULL,
    PRIMARY KEY (impc_parameter_orig_id)
);

CREATE TABLE impc_parameter_description_glucose (
    source_row INT NOT NULL,
    impc_parameter_orig_id INT NOT NULL,
    parameter_name VARCHAR(150) NOT NULL,
    parameter_description TEXT NULL,
    parameter_stable_id VARCHAR(50) NOT NULL,
    parameterId VARCHAR(50) NOT NULL,
    PRIMARY KEY (impc_parameter_orig_id)
);

CREATE TABLE impc_parameter_description_hair (
    source_row INT NOT NULL,
    impc_parameter_orig_id INT NOT NULL,
    parameter_name VARCHAR(150) NOT NULL,
    parameter_description TEXT NULL,
    parameter_stable_id VARCHAR(50) NOT NULL,
    parameterId VARCHAR(50) NOT NULL,
    PRIMARY KEY (impc_parameter_orig_id)
);

CREATE TABLE impc_parameter_description_heart (
    source_row INT NOT NULL,
    impc_parameter_orig_id INT NOT NULL,
    parameter_name VARCHAR(150) NOT NULL,
    parameter_description TEXT NULL,
    parameter_stable_id VARCHAR(50) NOT NULL,
    parameterId VARCHAR(50) NOT NULL,
    PRIMARY KEY (impc_parameter_orig_id)
);

CREATE TABLE impc_parameter_description_image (
    source_row INT NOT NULL,
    impc_parameter_orig_id INT NOT NULL,
    parameter_name VARCHAR(150) NOT NULL,
    parameter_description TEXT NULL,
    parameter_stable_id VARCHAR(50) NOT NULL,
    parameterId VARCHAR(50) NOT NULL,
    PRIMARY KEY (impc_parameter_orig_id)
);

CREATE TABLE impc_parameter_description_kidney (
    source_row INT NOT NULL,
    impc_parameter_orig_id INT NOT NULL,
    parameter_name VARCHAR(150) NOT NULL,
    parameter_description TEXT NULL,
    parameter_stable_id VARCHAR(50) NOT NULL,
    parameterId VARCHAR(50) NOT NULL,
    PRIMARY KEY (impc_parameter_orig_id)
);

CREATE TABLE impc_parameter_description_liver (
    source_row INT NOT NULL,
    impc_parameter_orig_id INT NOT NULL,
    parameter_name VARCHAR(150) NOT NULL,
    parameter_description TEXT NULL,
    parameter_stable_id VARCHAR(50) NOT NULL,
    parameterId VARCHAR(50) NOT NULL,
    PRIMARY KEY (impc_parameter_orig_id)
);

CREATE TABLE impc_parameter_description_lung (
    source_row INT NOT NULL,
    impc_parameter_orig_id INT NOT NULL,
    parameter_name VARCHAR(150) NOT NULL,
    parameter_description TEXT NULL,
    parameter_stable_id VARCHAR(50) NOT NULL,
    parameterId VARCHAR(50) NOT NULL,
    PRIMARY KEY (impc_parameter_orig_id)
);


CREATE TABLE impc_parameter_description_skin (
    source_row INT NOT NULL,
    impc_parameter_orig_id INT NOT NULL,
    parameter_name VARCHAR(150) NOT NULL,
    parameter_description TEXT NULL,
    parameter_stable_id VARCHAR(50) NOT NULL,
    parameterId VARCHAR(50) NOT NULL,
    PRIMARY KEY (impc_parameter_orig_id)
);

CREATE TABLE impc_parameter_description_weight (
    source_row INT NOT NULL,
    impc_parameter_orig_id INT NOT NULL,
    parameter_name VARCHAR(150) NOT NULL,
    parameter_description TEXT NULL,
    parameter_stable_id VARCHAR(50) NOT NULL,
    parameterId VARCHAR(50) NOT NULL,
    PRIMARY KEY (impc_parameter_orig_id)
);



### MANUALLY IMPORT THE CSV FILES WITH THE DATA IN AT THIS POINT
# IN BASIC FORMAT
# BEFORE PUTTING IN CORRECT TABLES

# there are 20 csv files to import


# Manually import these tables
### once imported relevant files, it makes new tables
# 3 of these 
# these are (data_cleaned, bespoke_homology_cleaned and group7_query_genes)



# press on each table and import the data for these files / tables
# 17 of these
## populate disease_information, impc_parameter_description, the 14 impc_parameter_description_* tables  and impc_procedure



# run this line by line if you want to empty the tables

#SET FOREIGN_KEY_CHECKS = 0;
#TRUNCATE TABLE lacz_expression;
#TRUNCATE TABLE analyses;
#TRUNCATE TABLE parameter_group_members;
#TRUNCATE TABLE parameter_groups;
#TRUNCATE TABLE parameter_procedures;
#TRUNCATE TABLE parameters;
#TRUNCATE TABLE procedures;
#TRUNCATE TABLE disease_model_genotypes;
#TRUNCATE TABLE gene_diseases;
#TRUNCATE TABLE diseases;
#TRUNCATE TABLE human_genes;
#TRUNCATE TABLE query_genes;
#TRUNCATE TABLE homologs;
#TRUNCATE TABLE homology_mouse_genes;
#TRUNCATE TABLE species;
#TRUNCATE TABLE alleles;
#truncate table common_ancestors;
#truncate table homology_types;
#truncate table genes;
#TRUNCATE TABLE strains;
#TRUNCATE TABLE life_stages;
#TRUNCATE TABLE tissues;
#TRUNCATE TABLE expression_statuses;
#SET FOREIGN_KEY_CHECKS = 1;

### THIS POPULATES TABLES ####

# subtables
CREATE OR REPLACE VIEW v_parameter_source AS
SELECT impc_parameter_orig_id, parameter_name, parameter_description, parameterId, NULL AS group_name
FROM impc_parameter_description
UNION ALL SELECT impc_parameter_orig_id, parameter_name, parameter_description, parameterId, 'image'  FROM impc_parameter_description_image
UNION ALL SELECT impc_parameter_orig_id, parameter_name, parameter_description, parameterId, 'cd8'    FROM impc_parameter_description_cd8
UNION ALL SELECT impc_parameter_orig_id, parameter_name, parameter_description, parameterId, 'kidney' FROM impc_parameter_description_kidney
UNION ALL SELECT impc_parameter_orig_id, parameter_name, parameter_description, parameterId, 'bone'   FROM impc_parameter_description_bone
UNION ALL SELECT impc_parameter_orig_id, parameter_name, parameter_description, parameterId, 'brain'  FROM impc_parameter_description_brain
UNION ALL SELECT impc_parameter_orig_id, parameter_name, parameter_description, parameterId, 'blood'  FROM impc_parameter_description_blood
UNION ALL SELECT impc_parameter_orig_id, parameter_name, parameter_description, parameterId, 'bone'  FROM impc_parameter_description_bone
UNION ALL SELECT impc_parameter_orig_id, parameter_name, parameter_description, parameterId, 'eye'  FROM impc_parameter_description_eye
UNION ALL SELECT impc_parameter_orig_id, parameter_name, parameter_description, parameterId, 'glucose'  FROM impc_parameter_description_glucose
UNION ALL SELECT impc_parameter_orig_id, parameter_name, parameter_description, parameterId, 'hair'  FROM impc_parameter_description_hair
UNION ALL SELECT impc_parameter_orig_id, parameter_name, parameter_description, parameterId, 'heart'  FROM impc_parameter_description_heart
UNION ALL SELECT impc_parameter_orig_id, parameter_name, parameter_description, parameterId, 'skin'  FROM impc_parameter_description_skin
UNION ALL SELECT impc_parameter_orig_id, parameter_name, parameter_description, parameterId, 'lung'  FROM impc_parameter_description_lung
UNION ALL SELECT impc_parameter_orig_id, parameter_name, parameter_description, parameterId, 'weight' FROM impc_parameter_description_weight;


CREATE OR REPLACE VIEW v_lacz_long AS
SELECT analysis_id, 'blood'           AS tissue_name, lacz_blood           AS expression_status FROM data_cleaned
UNION ALL SELECT analysis_id, 'brain',           lacz_brain           FROM data_cleaned
UNION ALL SELECT analysis_id, 'colon',           lacz_colon           FROM data_cleaned
UNION ALL SELECT analysis_id, 'eye',             lacz_eye             FROM data_cleaned
UNION ALL SELECT analysis_id, 'heart',           lacz_heart           FROM data_cleaned
UNION ALL SELECT analysis_id, 'kidney',          lacz_kidney          FROM data_cleaned
UNION ALL SELECT analysis_id, 'liver',           lacz_liver           FROM data_cleaned
UNION ALL SELECT analysis_id, 'lung',            lacz_lung            FROM data_cleaned
UNION ALL SELECT analysis_id, 'skeletal_muscle', lacz_skeletal_muscle FROM data_cleaned
UNION ALL SELECT analysis_id, 'skin',            lacz_skin            FROM data_cleaned
UNION ALL SELECT analysis_id, 'vascular_system', lacz_vascular_system FROM data_cleaned;


# GENES  (data_cleaned first, then disease-only genes)
INSERT into genes (gene_accession_id, gene_symbol)
SELECT TRIM(gene_accession_id), MIN(TRIM(gene_symbol))
FROM data_cleaned
WHERE gene_accession_id IS NOT NULL
  AND gene_symbol IS NOT NULL
GROUP BY TRIM(gene_accession_id);

INSERT INTO genes (gene_accession_id, gene_symbol)
SELECT TRIM(d.mgi_mouse_gene_id), MIN(TRIM(d.mouse_gene))
FROM disease_information d
WHERE d.mgi_mouse_gene_id IS NOT NULL
  AND d.mouse_gene IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM genes g
                  WHERE g.gene_accession_id = TRIM(d.mgi_mouse_gene_id))
GROUP BY TRIM(d.mgi_mouse_gene_id);

#Test if all genes are inserted
#SELECT COUNT(*) FROM genes;

# Alleles

insert INTO alleles (allele_symbol, gene_accession_id)
SELECT TRIM(allele_symbol), MIN(TRIM(gene_accession_id))
FROM data_cleaned
WHERE allele_symbol IS NOT NULL
  AND gene_accession_id IS NOT NULL
GROUP BY TRIM(allele_symbol);

#Test if all alleles are inserted
#SELECT COUNT(*) FROM alleles;

# strains
INSERT INTO strains (strain_name)
SELECT DISTINCT TRIM(strain_name)
FROM data_cleaned
WHERE strain_name IS NOT NULL AND TRIM(strain_name) <> '';

#Test if strains are inserted
#SELECT * FROM strains;

#life stages

INSERT INTO life_stages (life_stage_name)
SELECT DISTINCT TRIM(mouse_life_stage)
FROM data_cleaned
WHERE mouse_life_stage IS NOT NULL AND TRIM(mouse_life_stage) <> '';



#Test if lige stages are inserted
#SELECT * FROM life_stages;

# procedures

INSERT INTO procedures (procedure_name, procedure_description, is_mandatory)
SELECT s.n, s.d, s.m
FROM (SELECT TRIM(name) AS n, MAX(TRIM(description)) AS d, MAX(isMandatory) AS m
      FROM impc_procedure
      WHERE name IS NOT NULL
      GROUP BY TRIM(name)) s
WHERE NOT EXISTS (SELECT 1 FROM procedures p WHERE p.procedure_name = s.n);

#Test if all procedures are inserted
#SELECT COUNT(*) FROM procedures;

# parameters

INSERT INTO parameters (parameter_stable_id, parameter_name, parameter_description)
SELECT TRIM(parameterId), MIN(TRIM(parameter_name)), MIN(TRIM(parameter_description))
FROM v_parameter_source
WHERE parameterId IS NOT NULL
GROUP BY TRIM(parameterId);

# parameters only in the analyses
INSERT INTO parameters (parameter_stable_id, parameter_name)
SELECT TRIM(d.parameter_stable_id), MIN(COALESCE(NULLIF(TRIM(d.parameter_name), ''), TRIM(d.parameter_stable_id)))
FROM data_cleaned d
WHERE d.parameter_stable_id IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM parameters p
                  WHERE p.parameter_stable_id = TRIM(d.parameter_stable_id))
GROUP BY TRIM(d.parameter_stable_id);


#SET FOREIGN_KEY_CHECKS = 0;
#ALTER TABLE parameters MODIFY parameter_stable_id VARCHAR(100) NOT NULL;
#ALTER TABLE parameter_procedures MODIFY parameter_stable_id VARCHAR(100) NOT NULL;
#ALTER TABLE parameter_group_members MODIFY parameter_stable_id VARCHAR(100) NOT NULL;
#ALTER TABLE analyses MODIFY parameter_stable_id VARCHAR(100) NOT NULL;
#SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO parameter_procedures (impc_parameter_orig_id, parameter_stable_id, procedure_id)
SELECT s.impc_parameter_orig_id, MIN(TRIM(s.parameterId)), MIN(p.procedure_id)
FROM v_parameter_source s
JOIN impc_procedure ip ON ip.impcParameterOrigId = s.impc_parameter_orig_id
JOIN procedures p      ON p.procedure_name = TRIM(ip.name)
WHERE s.parameterId IS NOT NULL
GROUP BY s.impc_parameter_orig_id;


# parameter groups and members

INSERT INTO parameter_groups (group_name)
SELECT DISTINCT group_name
FROM v_parameter_source
WHERE group_name IS NOT NULL;

INSERT INTO parameter_group_members (parameter_stable_id, group_id)
SELECT DISTINCT TRIM(s.parameterId), g.group_id
FROM v_parameter_source s
JOIN parameter_groups g ON g.group_name = s.group_name
JOIN parameters p       ON p.parameter_stable_id = TRIM(s.parameterId)
WHERE s.group_name IS NOT NULL
  AND s.parameterId IS NOT NULL;

# analyses
INSERT INTO analyses (analysis_id, allele_symbol, parameter_stable_id, strain_id, life_stage_id, p_value, passed_sop)
SELECT TRIM(d.analysis_id),
       MIN(TRIM(d.allele_symbol)),
       MIN(TRIM(d.parameter_stable_id)),
       MIN(s.strain_id),
       MIN(l.life_stage_id),
       MIN(d.p_value),
       MIN(TRIM(d.QC) = 'Yes')
FROM data_cleaned d
JOIN strains s      ON s.strain_name = TRIM(d.strain_name)
JOIN life_stages l  ON l.life_stage_name = TRIM(d.mouse_life_stage)
WHERE d.analysis_id IS NOT NULL
  AND d.allele_symbol IS NOT NULL
  AND d.parameter_stable_id IS NOT NULL
  AND d.p_value IS NOT NULL
  AND d.QC IS NOT NULL
GROUP BY TRIM(d.analysis_id);


# lacz expression

INSERT INTO tissues (tissue_name)
SELECT DISTINCT tissue_name
FROM v_lacz_long
WHERE expression_status IS NOT NULL AND TRIM(expression_status) <> '';

INSERT INTO expression_statuses (status_name)
SELECT DISTINCT TRIM(expression_status)
FROM v_lacz_long
WHERE expression_status IS NOT NULL AND TRIM(expression_status) <> '';

INSERT INTO lacz_expression (analysis_id, tissue_id, status_id)
SELECT TRIM(z.analysis_id), t.tissue_id, MIN(es.status_id)
FROM v_lacz_long z
JOIN tissues t               ON t.tissue_name = z.tissue_name
JOIN expression_statuses es  ON es.status_name = TRIM(z.expression_status)
JOIN analyses a              ON a.analysis_id = TRIM(z.analysis_id)
WHERE z.expression_status IS NOT NULL AND TRIM(z.expression_status) <> ''
GROUP BY TRIM(z.analysis_id), t.tissue_id;

# query genes
#INSERT INTO query_genes (gene_accession_id)
#SELECT DISTINCT g.gene_accession_id
#FROM group7_query_genes q
#JOIN genes g ON g.gene_symbol       = TRIM(q.`query genes`)
#             OR g.gene_accession_id = TRIM(q.`query genes`)
#WHERE q.`query genes` IS NOT NULL;

INSERT INTO query_genes (gene_accession_id)
SELECT gene_accession_id
FROM genes
WHERE gene_symbol IN ('Rnf20', 'Ivd', 'Plcb2', 'Fkbp6', 'Mgst3');

# disease data
INSERT INTO human_genes (hgnc_id, human_gene_symbol, human_gene_name, gene_accession_id)
SELECT TRIM(hgnc_id), MIN(TRIM(human_gene_symbol)), MIN(TRIM(human_gene_name)), MIN(TRIM(mgi_mouse_gene_id))
FROM disease_information
WHERE hgnc_id IS NOT NULL
  AND mgi_mouse_gene_id IS NOT NULL
GROUP BY TRIM(hgnc_id);

INSERT INTO diseases (do_id, do_term_name)
SELECT TRIM(do_id), MIN(TRIM(do_name))
FROM disease_information
WHERE do_id IS NOT NULL
GROUP BY TRIM(do_id);

INSERT INTO gene_diseases (hgnc_id, do_id)
SELECT DISTINCT TRIM(di.hgnc_id), TRIM(di.do_id)
FROM disease_information di
JOIN human_genes h ON h.hgnc_id = TRIM(di.hgnc_id)
WHERE di.hgnc_id IS NOT NULL
  AND di.do_id IS NOT NULL;

INSERT INTO disease_model_genotypes (gene_disease_id, mgi_genotype_id)
SELECT DISTINCT gd.gene_disease_id, TRIM(di.mouse_genotype_id)
FROM disease_information di
JOIN gene_diseases gd ON gd.hgnc_id = TRIM(di.hgnc_id)
                     AND gd.do_id   = TRIM(di.do_id)
WHERE di.mouse_genotype_id IS NOT NULL;

# CM has file saved differently to JJ
#RENAME TABLE `bespoke_homology_long_unique` TO `bespoke_homology_cleaned`;

# homology

INSERT INTO species (species_name)
SELECT DISTINCT TRIM(species)
FROM bespoke_homology_cleaned
WHERE species IS NOT NULL AND TRIM(species) <> '';

# gene_accession_id is looked up by matching the mouse gene symbol (NULL if no match)
INSERT INTO homology_mouse_genes (mouse_ensembl_gene_id, mouse_gene_name, gene_accession_id)
SELECT TRIM(h.mouse_ensembl_id), MIN(TRIM(h.mouse_gene_name)), MIN(g.gene_accession_id)
FROM bespoke_homology_cleaned h
LEFT JOIN genes g ON g.gene_symbol = TRIM(h.mouse_gene_name)
WHERE h.mouse_ensembl_id IS NOT NULL
GROUP BY TRIM(h.mouse_ensembl_id);



# data truncated for pct_target_identical_to_query

INSERT INTO homology_types (homology_type_name)
SELECT DISTINCT TRIM(homology_type) FROM bespoke_homology_cleaned
WHERE homology_type IS NOT NULL AND TRIM(homology_type) <> '';

INSERT INTO common_ancestors (ancestor_name)
SELECT DISTINCT TRIM(last_common_ancestor) FROM bespoke_homology_cleaned
WHERE last_common_ancestor IS NOT NULL AND TRIM(last_common_ancestor) <> '';

INSERT INTO homologs (mouse_ensembl_gene_id, species_id, target_gene_stable_id, target_gene_name,
                      homology_type_id, ancestor_id, pct_target_identical_to_query)
SELECT TRIM(h.mouse_ensembl_id),
       s.species_id,
       TRIM(h.homolog_id),
       MIN(TRIM(h.homolog_name)),
       MIN(ht.homology_type_id),
       MIN(ca.ancestor_id),
       MIN(h.percent_identity)
FROM bespoke_homology_cleaned h
JOIN species s                   ON s.species_name = TRIM(h.species)
LEFT JOIN homology_types ht      ON ht.homology_type_name = TRIM(h.homology_type)
LEFT JOIN common_ancestors ca    ON ca.ancestor_name = TRIM(h.last_common_ancestor)
WHERE h.mouse_ensembl_id IS NOT NULL
  AND h.homolog_id IS NOT NULL
GROUP BY TRIM(h.mouse_ensembl_id), s.species_id, TRIM(h.homolog_id);

#Remove all staging tables where we imported the data earlier
#Make sure all data are inserted before running this
# also drop subtables made earlier
DROP table if EXISTS
	data_cleaned,
	bespoke_homology_cleaned, 
    disease_information,
    impc_parameter_description,
    impc_parameter_description_blood,
    impc_parameter_description_bone,
    impc_parameter_description_brain,
    impc_parameter_description_cd8,
    impc_parameter_description_eye,
    impc_parameter_description_glucose,
    impc_parameter_description_hair,
    impc_parameter_description_heart,
    impc_parameter_description_liver,
    impc_parameter_description_image,
    impc_parameter_description_kidney,
    impc_parameter_description_lung,
    impc_parameter_description_skin,
    impc_parameter_description_weight,
    impc_procedure,
    group7_query_genes;

DROP VIEW IF EXISTS v_lacz_long, v_parameter_source;

# HOW TO QUERY GENES FOR COLLABORATORS
# command(s) they should use to query the MySQL database for all information on their genotypes of interest,
#e.g. what parameter and parameter groups were used, what was the p-value achieved, is it
#linked to disease, what procedure do the parameters belong too, how does the genotypes
# relate to the bespoke task.


# EACH INDIVIDUAL TARGET GENE
# RNF20

SET @target_gene = 'Rnf20';
SELECT 
    g.gene_accession_id,
    g.gene_symbol,
    hg.hgnc_id,
    hg.human_gene_symbol,
    hg.human_gene_name,
    d.do_id,
    d.do_term_name,
    dmg.mgi_genotype_id
FROM genes g
LEFT JOIN human_genes hg            ON hg.gene_accession_id = g.gene_accession_id
LEFT JOIN gene_diseases gd          ON gd.hgnc_id = hg.hgnc_id
LEFT JOIN diseases d                ON d.do_id = gd.do_id
LEFT JOIN disease_model_genotypes dmg ON dmg.gene_disease_id = gd.gene_disease_id
WHERE g.gene_symbol = @target_gene;

SELECT 
    g.gene_symbol,
    a.allele_symbol,
    an.analysis_id,
    s.strain_name,
    ls.life_stage_name,
    p.parameter_stable_id,
    p.parameter_name,
    p.parameter_description,
    pr.procedure_name,
    pr.is_mandatory,
    pg.group_name AS parameter_group,
    an.p_value,
    an.passed_sop
FROM genes g
JOIN alleles a                      ON a.gene_accession_id = g.gene_accession_id
JOIN analyses an                    ON an.allele_symbol = a.allele_symbol
JOIN strains s                      ON s.strain_id = an.strain_id
JOIN life_stages ls                 ON ls.life_stage_id = an.life_stage_id
JOIN parameters p                   ON p.parameter_stable_id = an.parameter_stable_id
LEFT JOIN parameter_procedures pp   ON pp.parameter_stable_id = p.parameter_stable_id
LEFT JOIN procedures pr             ON pr.procedure_id = pp.procedure_id
LEFT JOIN parameter_group_members pgm ON pgm.parameter_stable_id = p.parameter_stable_id
LEFT JOIN parameter_groups pg       ON pg.group_id = pgm.group_id
WHERE g.gene_symbol = @target_gene
ORDER BY an.p_value ASC;

SELECT 
    g.gene_symbol,
    a.allele_symbol,
    an.analysis_id,
    ls.life_stage_name,
    t.tissue_name,
    es.status_name AS expression_status
FROM genes g
JOIN alleles a                ON a.gene_accession_id = g.gene_accession_id
JOIN analyses an              ON an.allele_symbol = a.allele_symbol
JOIN life_stages ls           ON ls.life_stage_id = an.life_stage_id
JOIN lacz_expression le       ON le.analysis_id = an.analysis_id
JOIN tissues t                ON t.tissue_id = le.tissue_id
JOIN expression_statuses es   ON es.status_id = le.status_id
WHERE g.gene_symbol = @target_gene
ORDER BY an.analysis_id, t.tissue_name;

SELECT 
    g.gene_symbol,
    hmg.mouse_ensembl_gene_id,
    sp.species_name AS target_species,
    hom.target_gene_stable_id,
    hom.target_gene_name,
    ht.homology_type_name AS homology_type,
    ca.ancestor_name AS last_common_ancestor,
    hom.pct_target_identical_to_query
FROM query_genes q
JOIN genes g                  ON g.gene_accession_id = q.gene_accession_id
JOIN homology_mouse_genes hmg ON hmg.gene_accession_id = g.gene_accession_id
JOIN homologs hom             ON hom.mouse_ensembl_gene_id = hmg.mouse_ensembl_gene_id
JOIN species sp               ON sp.species_id = hom.species_id
LEFT JOIN homology_types ht   ON ht.homology_type_id = hom.homology_type_id
LEFT JOIN common_ancestors ca ON ca.ancestor_id = hom.ancestor_id
ORDER BY g.gene_symbol, sp.species_name, hom.pct_target_identical_to_query DESC;


# Ivd

SET @target_gene = 'Ivd';
SELECT 
    g.gene_accession_id,
    g.gene_symbol,
    hg.hgnc_id,
    hg.human_gene_symbol,
    hg.human_gene_name,
    d.do_id,
    d.do_term_name,
    dmg.mgi_genotype_id
FROM genes g
LEFT JOIN human_genes hg            ON hg.gene_accession_id = g.gene_accession_id
LEFT JOIN gene_diseases gd          ON gd.hgnc_id = hg.hgnc_id
LEFT JOIN diseases d                ON d.do_id = gd.do_id
LEFT JOIN disease_model_genotypes dmg ON dmg.gene_disease_id = gd.gene_disease_id
WHERE g.gene_symbol = @target_gene;

SELECT 
    g.gene_symbol,
    a.allele_symbol,
    an.analysis_id,
    s.strain_name,
    ls.life_stage_name,
    p.parameter_stable_id,
    p.parameter_name,
    p.parameter_description,
    pr.procedure_name,
    pr.is_mandatory,
    pg.group_name AS parameter_group,
    an.p_value,
    an.passed_sop
FROM genes g
JOIN alleles a                      ON a.gene_accession_id = g.gene_accession_id
JOIN analyses an                    ON an.allele_symbol = a.allele_symbol
JOIN strains s                      ON s.strain_id = an.strain_id
JOIN life_stages ls                 ON ls.life_stage_id = an.life_stage_id
JOIN parameters p                   ON p.parameter_stable_id = an.parameter_stable_id
LEFT JOIN parameter_procedures pp   ON pp.parameter_stable_id = p.parameter_stable_id
LEFT JOIN procedures pr             ON pr.procedure_id = pp.procedure_id
LEFT JOIN parameter_group_members pgm ON pgm.parameter_stable_id = p.parameter_stable_id
LEFT JOIN parameter_groups pg       ON pg.group_id = pgm.group_id
WHERE g.gene_symbol = @target_gene
ORDER BY an.p_value ASC;

SELECT 
    g.gene_symbol,
    a.allele_symbol,
    an.analysis_id,
    ls.life_stage_name,
    t.tissue_name,
    es.status_name AS expression_status
FROM genes g
JOIN alleles a                ON a.gene_accession_id = g.gene_accession_id
JOIN analyses an              ON an.allele_symbol = a.allele_symbol
JOIN life_stages ls           ON ls.life_stage_id = an.life_stage_id
JOIN lacz_expression le       ON le.analysis_id = an.analysis_id
JOIN tissues t                ON t.tissue_id = le.tissue_id
JOIN expression_statuses es   ON es.status_id = le.status_id
WHERE g.gene_symbol = @target_gene
ORDER BY an.analysis_id, t.tissue_name;

SSELECT 
    g.gene_symbol,
    hmg.mouse_ensembl_gene_id,
    sp.species_name AS target_species,
    hom.target_gene_stable_id,
    hom.target_gene_name,
    ht.homology_type_name AS homology_type,
    ca.ancestor_name AS last_common_ancestor,
    hom.pct_target_identical_to_query
FROM query_genes q
JOIN genes g                  ON g.gene_accession_id = q.gene_accession_id
JOIN homology_mouse_genes hmg ON hmg.gene_accession_id = g.gene_accession_id
JOIN homologs hom             ON hom.mouse_ensembl_gene_id = hmg.mouse_ensembl_gene_id
JOIN species sp               ON sp.species_id = hom.species_id
LEFT JOIN homology_types ht   ON ht.homology_type_id = hom.homology_type_id
LEFT JOIN common_ancestors ca ON ca.ancestor_id = hom.ancestor_id
ORDER BY g.gene_symbol, sp.species_name, hom.pct_target_identical_to_query DESC;


# PLCB2

SET @target_gene = 'Plcb2';
SELECT 
    g.gene_accession_id,
    g.gene_symbol,
    hg.hgnc_id,
    hg.human_gene_symbol,
    hg.human_gene_name,
    d.do_id,
    d.do_term_name,
    dmg.mgi_genotype_id
FROM genes g
LEFT JOIN human_genes hg            ON hg.gene_accession_id = g.gene_accession_id
LEFT JOIN gene_diseases gd          ON gd.hgnc_id = hg.hgnc_id
LEFT JOIN diseases d                ON d.do_id = gd.do_id
LEFT JOIN disease_model_genotypes dmg ON dmg.gene_disease_id = gd.gene_disease_id
WHERE g.gene_symbol = @target_gene;

SELECT 
    g.gene_symbol,
    a.allele_symbol,
    an.analysis_id,
    s.strain_name,
    ls.life_stage_name,
    p.parameter_stable_id,
    p.parameter_name,
    p.parameter_description,
    pr.procedure_name,
    pr.is_mandatory,
    pg.group_name AS parameter_group,
    an.p_value,
    an.passed_sop
FROM genes g
JOIN alleles a                      ON a.gene_accession_id = g.gene_accession_id
JOIN analyses an                    ON an.allele_symbol = a.allele_symbol
JOIN strains s                      ON s.strain_id = an.strain_id
JOIN life_stages ls                 ON ls.life_stage_id = an.life_stage_id
JOIN parameters p                   ON p.parameter_stable_id = an.parameter_stable_id
LEFT JOIN parameter_procedures pp   ON pp.parameter_stable_id = p.parameter_stable_id
LEFT JOIN procedures pr             ON pr.procedure_id = pp.procedure_id
LEFT JOIN parameter_group_members pgm ON pgm.parameter_stable_id = p.parameter_stable_id
LEFT JOIN parameter_groups pg       ON pg.group_id = pgm.group_id
WHERE g.gene_symbol = @target_gene
ORDER BY an.p_value ASC;

SELECT 
    g.gene_symbol,
    a.allele_symbol,
    an.analysis_id,
    ls.life_stage_name,
    t.tissue_name,
    es.status_name AS expression_status
FROM genes g
JOIN alleles a                ON a.gene_accession_id = g.gene_accession_id
JOIN analyses an              ON an.allele_symbol = a.allele_symbol
JOIN life_stages ls           ON ls.life_stage_id = an.life_stage_id
JOIN lacz_expression le       ON le.analysis_id = an.analysis_id
JOIN tissues t                ON t.tissue_id = le.tissue_id
JOIN expression_statuses es   ON es.status_id = le.status_id
WHERE g.gene_symbol = @target_gene
ORDER BY an.analysis_id, t.tissue_name;

SELECT 
    g.gene_symbol,
    hmg.mouse_ensembl_gene_id,
    sp.species_name AS target_species,
    hom.target_gene_stable_id,
    hom.target_gene_name,
    ht.homology_type_name AS homology_type,
    ca.ancestor_name AS last_common_ancestor,
    hom.pct_target_identical_to_query
FROM query_genes q
JOIN genes g                  ON g.gene_accession_id = q.gene_accession_id
JOIN homology_mouse_genes hmg ON hmg.gene_accession_id = g.gene_accession_id
JOIN homologs hom             ON hom.mouse_ensembl_gene_id = hmg.mouse_ensembl_gene_id
JOIN species sp               ON sp.species_id = hom.species_id
LEFT JOIN homology_types ht   ON ht.homology_type_id = hom.homology_type_id
LEFT JOIN common_ancestors ca ON ca.ancestor_id = hom.ancestor_id
ORDER BY g.gene_symbol, sp.species_name, hom.pct_target_identical_to_query DESC;


# FKBP6
SET @target_gene = 'Fkbp6';
SELECT 
    g.gene_accession_id,
    g.gene_symbol,
    hg.hgnc_id,
    hg.human_gene_symbol,
    hg.human_gene_name,
    d.do_id,
    d.do_term_name,
    dmg.mgi_genotype_id
FROM genes g
LEFT JOIN human_genes hg            ON hg.gene_accession_id = g.gene_accession_id
LEFT JOIN gene_diseases gd          ON gd.hgnc_id = hg.hgnc_id
LEFT JOIN diseases d                ON d.do_id = gd.do_id
LEFT JOIN disease_model_genotypes dmg ON dmg.gene_disease_id = gd.gene_disease_id
WHERE g.gene_symbol = @target_gene;

SELECT 
    g.gene_symbol,
    a.allele_symbol,
    an.analysis_id,
    s.strain_name,
    ls.life_stage_name,
    p.parameter_stable_id,
    p.parameter_name,
    p.parameter_description,
    pr.procedure_name,
    pr.is_mandatory,
    pg.group_name AS parameter_group,
    an.p_value,
    an.passed_sop
FROM genes g
JOIN alleles a                      ON a.gene_accession_id = g.gene_accession_id
JOIN analyses an                    ON an.allele_symbol = a.allele_symbol
JOIN strains s                      ON s.strain_id = an.strain_id
JOIN life_stages ls                 ON ls.life_stage_id = an.life_stage_id
JOIN parameters p                   ON p.parameter_stable_id = an.parameter_stable_id
LEFT JOIN parameter_procedures pp   ON pp.parameter_stable_id = p.parameter_stable_id
LEFT JOIN procedures pr             ON pr.procedure_id = pp.procedure_id
LEFT JOIN parameter_group_members pgm ON pgm.parameter_stable_id = p.parameter_stable_id
LEFT JOIN parameter_groups pg       ON pg.group_id = pgm.group_id
WHERE g.gene_symbol = @target_gene
ORDER BY an.p_value ASC;

SELECT 
    g.gene_symbol,
    a.allele_symbol,
    an.analysis_id,
    ls.life_stage_name,
    t.tissue_name,
    es.status_name AS expression_status
FROM genes g
JOIN alleles a                ON a.gene_accession_id = g.gene_accession_id
JOIN analyses an              ON an.allele_symbol = a.allele_symbol
JOIN life_stages ls           ON ls.life_stage_id = an.life_stage_id
JOIN lacz_expression le       ON le.analysis_id = an.analysis_id
JOIN tissues t                ON t.tissue_id = le.tissue_id
JOIN expression_statuses es   ON es.status_id = le.status_id
WHERE g.gene_symbol = @target_gene
ORDER BY an.analysis_id, t.tissue_name;

SELECT 
    g.gene_symbol,
    hmg.mouse_ensembl_gene_id,
    sp.species_name AS target_species,
    hom.target_gene_stable_id,
    hom.target_gene_name,
    ht.homology_type_name AS homology_type,
    ca.ancestor_name AS last_common_ancestor,
    hom.pct_target_identical_to_query
FROM query_genes q
JOIN genes g                  ON g.gene_accession_id = q.gene_accession_id
JOIN homology_mouse_genes hmg ON hmg.gene_accession_id = g.gene_accession_id
JOIN homologs hom             ON hom.mouse_ensembl_gene_id = hmg.mouse_ensembl_gene_id
JOIN species sp               ON sp.species_id = hom.species_id
LEFT JOIN homology_types ht   ON ht.homology_type_id = hom.homology_type_id
LEFT JOIN common_ancestors ca ON ca.ancestor_id = hom.ancestor_id
ORDER BY g.gene_symbol, sp.species_name, hom.pct_target_identical_to_query DESC;

# MGST3
SET @target_gene = 'Mgst3';
SELECT 
    g.gene_accession_id,
    g.gene_symbol,
    hg.hgnc_id,
    hg.human_gene_symbol,
    hg.human_gene_name,
    d.do_id,
    d.do_term_name,
    dmg.mgi_genotype_id
FROM genes g
LEFT JOIN human_genes hg            ON hg.gene_accession_id = g.gene_accession_id
LEFT JOIN gene_diseases gd          ON gd.hgnc_id = hg.hgnc_id
LEFT JOIN diseases d                ON d.do_id = gd.do_id
LEFT JOIN disease_model_genotypes dmg ON dmg.gene_disease_id = gd.gene_disease_id
WHERE g.gene_symbol = @target_gene;

SELECT 
    g.gene_symbol,
    a.allele_symbol,
    an.analysis_id,
    s.strain_name,
    ls.life_stage_name,
    p.parameter_stable_id,
    p.parameter_name,
    p.parameter_description,
    pr.procedure_name,
    pr.is_mandatory,
    pg.group_name AS parameter_group,
    an.p_value,
    an.passed_sop
FROM genes g
JOIN alleles a                      ON a.gene_accession_id = g.gene_accession_id
JOIN analyses an                    ON an.allele_symbol = a.allele_symbol
JOIN strains s                      ON s.strain_id = an.strain_id
JOIN life_stages ls                 ON ls.life_stage_id = an.life_stage_id
JOIN parameters p                   ON p.parameter_stable_id = an.parameter_stable_id
LEFT JOIN parameter_procedures pp   ON pp.parameter_stable_id = p.parameter_stable_id
LEFT JOIN procedures pr             ON pr.procedure_id = pp.procedure_id
LEFT JOIN parameter_group_members pgm ON pgm.parameter_stable_id = p.parameter_stable_id
LEFT JOIN parameter_groups pg       ON pg.group_id = pgm.group_id
WHERE g.gene_symbol = @target_gene
ORDER BY an.p_value ASC;

SELECT 
    g.gene_symbol,
    a.allele_symbol,
    an.analysis_id,
    ls.life_stage_name,
    t.tissue_name,
    es.status_name AS expression_status
FROM genes g
JOIN alleles a                ON a.gene_accession_id = g.gene_accession_id
JOIN analyses an              ON an.allele_symbol = a.allele_symbol
JOIN life_stages ls           ON ls.life_stage_id = an.life_stage_id
JOIN lacz_expression le       ON le.analysis_id = an.analysis_id
JOIN tissues t                ON t.tissue_id = le.tissue_id
JOIN expression_statuses es   ON es.status_id = le.status_id
WHERE g.gene_symbol = @target_gene
ORDER BY an.analysis_id, t.tissue_name;

SELECT 
    g.gene_symbol,
    hmg.mouse_ensembl_gene_id,
    sp.species_name AS target_species,
    hom.target_gene_stable_id,
    hom.target_gene_name,
    ht.homology_type_name AS homology_type,
    ca.ancestor_name AS last_common_ancestor,
    hom.pct_target_identical_to_query
FROM query_genes q
JOIN genes g                  ON g.gene_accession_id = q.gene_accession_id
JOIN homology_mouse_genes hmg ON hmg.gene_accession_id = g.gene_accession_id
JOIN homologs hom             ON hom.mouse_ensembl_gene_id = hmg.mouse_ensembl_gene_id
JOIN species sp               ON sp.species_id = hom.species_id
LEFT JOIN homology_types ht   ON ht.homology_type_id = hom.homology_type_id
LEFT JOIN common_ancestors ca ON ca.ancestor_id = hom.ancestor_id
ORDER BY g.gene_symbol, sp.species_name, hom.pct_target_identical_to_query DESC;


# ALL OF THE GENOTYPES OF INTEREST
# Rnf20, Ivd, Plcb2, Fkbp6, Mgst3

SELECT 
    g.gene_accession_id,
    g.gene_symbol,
    hg.hgnc_id,
    hg.human_gene_symbol,
    hg.human_gene_name,
    d.do_id,
    d.do_term_name,
    dmg.mgi_genotype_id
FROM query_genes q
JOIN genes g                          ON g.gene_accession_id = q.gene_accession_id
LEFT JOIN human_genes hg              ON hg.gene_accession_id = g.gene_accession_id
LEFT JOIN gene_diseases gd            ON gd.hgnc_id = hg.hgnc_id
LEFT JOIN diseases d                  ON d.do_id = gd.do_id
LEFT JOIN disease_model_genotypes dmg ON dmg.gene_disease_id = gd.gene_disease_id
ORDER BY g.gene_symbol, d.do_term_name;

SELECT 
    g.gene_symbol,
    a.allele_symbol,
    an.analysis_id,
    s.strain_name,
    ls.life_stage_name,
    p.parameter_stable_id,
    p.parameter_name,
    p.parameter_description,
    pr.procedure_name,
    pr.is_mandatory,
    pg.group_name AS parameter_group,
    an.p_value,
    an.passed_sop
FROM query_genes q
JOIN genes g                          ON g.gene_accession_id = q.gene_accession_id
JOIN alleles a                        ON a.gene_accession_id = g.gene_accession_id
JOIN analyses an                      ON an.allele_symbol = a.allele_symbol
JOIN strains s                        ON s.strain_id = an.strain_id
JOIN life_stages ls                   ON ls.life_stage_id = an.life_stage_id
JOIN parameters p                     ON p.parameter_stable_id = an.parameter_stable_id
LEFT JOIN parameter_procedures pp     ON pp.parameter_stable_id = p.parameter_stable_id
LEFT JOIN procedures pr               ON pr.procedure_id = pp.procedure_id
LEFT JOIN parameter_group_members pgm ON pgm.parameter_stable_id = p.parameter_stable_id
LEFT JOIN parameter_groups pg         ON pg.group_id = pgm.group_id
ORDER BY g.gene_symbol, an.p_value ASC;

SELECT 
    g.gene_symbol,
    a.allele_symbol,
    an.analysis_id,
    ls.life_stage_name,
    t.tissue_name,
    es.status_name AS expression_status
FROM query_genes q
JOIN genes g                  ON g.gene_accession_id = q.gene_accession_id
JOIN alleles a                ON a.gene_accession_id = g.gene_accession_id
JOIN analyses an              ON an.allele_symbol = a.allele_symbol
JOIN life_stages ls           ON ls.life_stage_id = an.life_stage_id
JOIN lacz_expression le       ON le.analysis_id = an.analysis_id
JOIN tissues t                ON t.tissue_id = le.tissue_id
JOIN expression_statuses es   ON es.status_id = le.status_id
ORDER BY g.gene_symbol, an.analysis_id, t.tissue_name;

SELECT 
    g.gene_symbol,
    hmg.mouse_ensembl_gene_id,
    sp.species_name AS target_species,
    hom.target_gene_stable_id,
    hom.target_gene_name,
    ht.homology_type_name AS homology_type,
    ca.ancestor_name AS last_common_ancestor,
    hom.pct_target_identical_to_query
FROM query_genes q
JOIN genes g                  ON g.gene_accession_id = q.gene_accession_id
JOIN homology_mouse_genes hmg ON hmg.gene_accession_id = g.gene_accession_id
JOIN homologs hom             ON hom.mouse_ensembl_gene_id = hmg.mouse_ensembl_gene_id
JOIN species sp               ON sp.species_id = hom.species_id
LEFT JOIN homology_types ht   ON ht.homology_type_id = hom.homology_type_id
LEFT JOIN common_ancestors ca ON ca.ancestor_id = hom.ancestor_id
ORDER BY g.gene_symbol, sp.species_name, hom.pct_target_identical_to_query DESC;



