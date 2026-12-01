# 0. Load Packages -------------------------------------

library(shiny)
library(ggplot2)
library(dplyr)
library(tidyr)
library(pheatmap)


# 1. Data Preparation ---------------------------------

data <- read.csv("../../results/data_cleaned.csv")

##1.1 Check the data --------------
dim(data)
summary(data)
summary(data$p_value)
summary(data$parameter_stable_id)
summary(data$parameter_name)
summary(data$gene_symbol)

###1.1.1 Plot 1 - Phenotypes for a selected knockout genotype----------

###1.1.2 Plot 2 - Genotypes for a selected phenotype-----------------

####check the repeated parameter name-id combination
length(unique(data$parameter_stable_id))
phenotype_counts <- data %>%
  count(parameter_stable_id, parameter_name, sort = TRUE)
head(phenotype_counts)
summary(phenotype_counts)
####check the repeated gene name
selected_1_phenotype <- data %>%
  filter(parameter_name == "Fasted blood glucose concentration") #select one parameter name as example
length(unique(selected_1_phenotype$parameter_name)) #1
length(unique(selected_1_phenotype$parameter_stable_id)) #4 # parameter name-id : 1-many
length(unique(selected_1_phenotype$gene_symbol))#98
selected_1_phenotype %>%
  distinct(gene_symbol, allele_symbol) %>% nrow() #98
####check repeats of 1 gene 
head(selected_1_phenotype$gene_symbol)
selected_1phe_1gene <- selected_1_phenotype %>% 
  filter(gene_symbol == "Prkab1")
####check gene+allele combinations in one phenotype name
genotype_counts <- selected_1_phenotype %>%
  count(gene_symbol, allele_symbol, sort = TRUE)
genotype_counts_rep <- genotype_counts %>% filter(n > 1)


###1.1.3 Plot 3 - Cluster--------------------------
strains <- sort(unique(data$strain_name))

length(unique(data$gene_symbol)) #2845
length(unique(data$parameter_name)) #1101
length(unique(data$parameter_stable_id)) #1785
data %>%
  distinct(parameter_stable_id, parameter_name) %>%
  nrow() #1785



##1.2 Preparation--------
###Create y label
data$label_p <- paste(
  data$parameter_name,
  data$parameter_stable_id,
  sep = " | ")
data$label_g <- paste(
  data$gene_symbol,
  data$gene_accession_id,
  sep = " | ")

###Order
data <- data %>% arrange(p_value)

###Create a significant column (p value 0.0001, 0.05 )
data$significance_level <- ifelse(data$p_value < 0.0001, "p < 0.0001",
                                  ifelse(data$p_value < 0.05, "0.0001 <= p < 0.05",
                                         "Non-significant")
)  
data$significance_level <- factor(data$significance_level,
                                  levels = c("p < 0.0001",
                                             "0.0001 <= p < 0.05",
                                             "Non-significant")
)
table(data$significance_level)
levels(data$significance_level)

###Create a log P_value
data$p_value_log <- log10( ifelse(data$p_value == 0, 1e-10, data$p_value) )





# 2. UI ------------------------------------------------

ui <- fluidPage(
  
  titlePanel("Mouse Phenotype Analysis Dashboard"),
  
  tabsetPanel( #create a Tab
    ##2.1 plot 1---------
    tabPanel("Plot 1 - Phenotypes for a selected mouse knockout", 
             ###select gene option------
             selectInput(
               inputId = "gene1",
               label = "Select a gene:",
               choices = sort(unique(data$gene_symbol)),
               selected = "Rnf20"
             ),
             ###select gene allele------
             selectInput(
               inputId = "allele1",
               label = "Select an allele:",
               choices = NULL
             ),
             ###Linear/ Logarithmic option
             radioButtons(
               inputId = "scale1",
               label = "P-value scale:",
               choices = c("Linear" = "linear",
                           "Logarithmic" = "log"),
               selected = "linear",
               inline = TRUE
             ),
             ###select the height of the two plot------
             sliderInput(
               inputId = "height_all1",
               label = "All Phenotypes Plot Height:",
               min = 300,
               max = 3000,
               value = 1800,
               step = 100
             ),
             sliderInput(
               inputId = "height_sig1",
               label = "Significant Phenotypes Plot Height:",
               min = 300,
               max = 2000,
               value = 600,
               step = 100
             ),
             
             ###plot size------
             uiOutput("plot1_h"),
             uiOutput("plot1_sig_h"),
             plotOutput("plot1_bar")
    ),
    
    ##2.2 plot 2---------
    tabPanel("Plot 2 - Knockout genes tested for a Selected Phenotype", 
             ###select phenotype option------
             selectInput(
               inputId = "phenotype2",
               label = "Select a phenotype or id:",
               choices = sort(unique(data$label_p)),
               selected = "Fasted blood glucose concentration | IMPC_IPG_010_001"
             ),
             ###select gene-----
             selectInput(
               inputId = "gene2",
               label = "Select a gene:",
               choices = NULL
             ),
             ###select gene allele------
             selectInput(
               inputId = "allele2",
               label = "Select an allele:",
               choices = NULL
             ),
             ###Linear/ Logarithmic option
             radioButtons(
               inputId = "scale2",
               label = "P-value scale:",
               choices = c("Linear" = "linear",
                           "Logarithmic" = "log"),
               selected = "linear",
               inline = TRUE
             ),
             ###select the height of the two plot------
             sliderInput(
               inputId = "height_all2",
               label = "All Genotype Plot Height:",
               min = 300,
               max = 3000,
               value = 1800,
               step = 100
             ),
             sliderInput(
               inputId = "height_sig2",
               label = "Significant Genotype Plot Height:",
               min = 300,
               max = 2000,
               value = 600,
               step = 100
             ),
             
             ###plot size------
             uiOutput("plot2_h"),
             uiOutput("plot2_sig_h"),
             plotOutput("plot2_bar")
    ),
    ##2.3 plot 3---------
    tabPanel("Plot 3 - Gene Clustering", 
             ###Select strain----
             selectInput("strain", "Select Strain:",
                         choices = strains, selected = "C57BL/6NCrl"),
             ###Select number of genes----
             numericInput("n_genes", "Number of Genes:",
                          value = 10, min = 2, 
                          max = length(unique(data$gene_symbol))), 
             ###Select number of phenotype----
             numericInput("n_phenotypes", "Number of Phenotypes:",
                          value = 18, min = 2, 
                          max = length(unique(data$parameter_stable_id))),
             ###select gene name----
             selectInput("selected_genes","Select Genes (Optional):",
                         choices = NULL, multiple = TRUE),
             ###select gene name----
             selectInput("selected_phenotypes", "Select Phenotypes (Optional):",
                         choices = NULL, multiple = TRUE),
             ###Select p-value aggregation method----
             radioButtons(inputId = "aggregation_method",
                          label = "P-value aggregation method:",
                          choices = c("Minimum" = "min",
                                      "Maximum" = "max",
                                      "Mean" = "mean"),
                          selected = "min",
                          inline = TRUE
             ),
             ###update button-----
             actionButton("update_plot3", "Update Heatmap"),
             ###Size of heatmap
             textOutput("clustering_status"),
             imageOutput("plot3", width = "100%") #because plotOutput() load slowly
    )
  )
)


# 3. Server --------------------------------------------

server <- function(input, output, session) {
  ##3.1 plot 1-------------------------------------
  ###Select reactive data--------
  selected_data1 <- reactive({
    req(input$gene1, input$allele1)
    #select gene
    selectedGene1 <- filter(data, gene_symbol == input$gene1)
    #judge whether to select alleles
    if (input$allele1 != "All"){
      selectedGene1 <- filter(selectedGene1, allele_symbol == input$allele1)
    } 
    # Define the Y-axis label order # Repeated labels share the same Y-axis position 
    selectedGene1$label_p <- factor(selectedGene1$label_p,
                                    levels = unique(selectedGene1$label_p)) #rev()     
    #!!!like 'Vax1' gene, there are repeat experiments(same parameter name and parameter stable id) and different p value. So there are two points in the same Y axis.
    selectedGene1
  })
  selected_sig1 <- reactive({
    selected_data1() %>%
      filter(p_value < 0.05)
  })
  
  ###Count significance groups
  plot1_counts <- reactive({
    selected_data1() %>%
      count(significance_level, .drop = FALSE)
  })
  
  ###Output Plot1A: all (plot1)-------
  output$plot1 <- renderPlot({
    ggplot(selected_data1(), aes(
      x = if (input$scale1 == "log") p_value_log else p_value, y = label_p)) + #Change the X label when the p value changed
      geom_point(aes(color = significance_level)) +
      scale_color_manual(
        name = "Statistical significance",
        values = c(
          "p < 0.0001" = "red",
          "0.0001 <= p < 0.05" = "orange",
          "Non-significant" = "blue")) + #Add a level of p value
      geom_vline( xintercept = if (input$scale1 == "log") {
        log10(c(0.0001, 0.05))
      } else {
        c(0.0001, 0.05)
      },  # 0.0001 line
      linetype = "dashed") +
      scale_x_continuous(
        limits = if (input$scale1 == "linear") c(0, 1) 
        else NULL) + # plot scale
      labs(title = paste("Phenotypes for", input$gene1), 
           x = if (input$scale1 == "log") {
             "log10(P-value)"
           } else {
             "P-value"
           },
           y = "Parameter name | Parameter stable id") +
      theme_grey()+ #background-grey
      theme(legend.position = "bottom",  #change legend into bottom
            plot.title = element_text(hjust = 0.5, face = "bold", size = 14) #set the title
      ) 
  })
  ####change the height of the plot1_all
  output$plot1_h <- renderUI({
    plotOutput("plot1",height = paste0(input$height_all1, "px"))
  })
  
  
  ###Output Plot1B: significant plot (plot1_sig)--------
  output$plot1_sig <- renderPlot({
    validate( #when no significant, it output sentence.
      need(nrow(selected_sig1()) > 0, "No significant phenotypes found (p < 0.05)"))
    ggplot(selected_sig1(), aes(x = if (input$scale1 == "log") p_value_log else p_value,
                                y = label_p)) +
      geom_point(aes(color = significance_level)) +
      scale_color_manual(
        name = "Statistical significance",
        values = c( "p < 0.0001" = "red", 
                    "0.0001 <= p < 0.05" = "orange"
        )) +
      scale_x_continuous(
        limits = if (input$scale1 == "linear") c(0, 0.05) 
        else NULL) + # plot scale
      labs(title = paste( "Significant Phenotypes (p < 0.05) of",input$gene1), 
           x = if (input$scale1 == "log") {
             "log10(P-value)"
           } else {"P-value"},
           y = "Parameter name | Parameter stable id") +
      theme_minimal() + #background-white
      theme(legend.position = "bottom", #Because the label colors exceed two
            plot.title = element_text(hjust = 0.5, face = "bold", size = 14)) #set the title
  })
  
  #Bar chart Plot 1C
  output$plot1_bar <- renderPlot({
    ggplot(plot1_counts(), aes(x = significance_level,y = n,
                               fill = significance_level)) +
      geom_col(width = 0.6) +
      geom_text(aes(label = n), vjust = -0.5, size = 5) +
      scale_fill_manual( name = "Statistical significance",
                         values = c("p < 0.0001" = "red",
                                    "0.0001 <= p < 0.05" = "orange",
                                    "Non-significant" = "blue")) +
      scale_y_continuous(
        expand = expansion(mult = c(0, 0.1))
      ) +
      labs(title = paste("Number of Tests for", input$gene1),
           x = "Significance Group",
           y = "Number of Tests") +
      theme_minimal() +
      theme(legend.position = "bottom")
  })
  
  
  ####change the height of the plot_sig
  output$plot1_sig_h <- renderUI({
    plotOutput(
      "plot1_sig",
      height = paste0(input$height_sig1, "px")
    )
  })
  ###select allele----------
  #!!like 'Dbn1' gene. it has two alleles.
  observeEvent(input$gene1, {
    alleles <- sort(unique(
      data$allele_symbol[data$gene_symbol == input$gene1])
    )
    
    updateSelectInput(
      session,
      inputId = "allele1",
      choices = c("All", alleles),
      selected = "All"
    )})
  
  ##3.2 plot 2-------------------------------------
  ###Select reactive data------
  selected_data2 <- reactive({
    req(input$phenotype2, input$gene2, input$allele2)
    #select phenotype name or id
    selectedPhenotype2 <- filter(data, label_p == input$phenotype2)
    
    # judge whether to select gene
    if (input$gene2 != "All"){
      selectedPhenotype2 <- filter(selectedPhenotype2, label_g == input$gene2)}
    #judge whether to select alleles
    if (input$allele2 != "All"){
      selectedPhenotype2 <- filter(selectedPhenotype2, allele_symbol == input$allele2)} 
    #order y-axis labels
    selectedPhenotype2$label_g <- factor(
      selectedPhenotype2$label_g, levels = unique(selectedPhenotype2$label_g))
    selectedPhenotype2
  })
  
  selected_sig2 <- reactive({
    selected_data2() %>%
      filter(p_value < 0.05)
  })
  
  ###Count significance groups
  plot2_counts <- reactive({
    selected_data2() %>%
      count(significance_level, .drop = FALSE)
  })
  
  
  ###Output Plot2A: all (plot2)-----
  output$plot2 <- renderPlot({
    ggplot(selected_data2(), aes(
      x = if (input$scale2 == "log") p_value_log else p_value, y = label_g)) + #Change the X label when the p value changed
      geom_point(aes(color = significance_level)) +
      scale_color_manual(
        name = "Statistical significance",
        values = c("p < 0.0001" = "red",
                   "0.0001 <= p < 0.05" = "orange",
                   "Non-significant" = "blue")) + #Add a level of p value
      geom_vline(xintercept = if (input$scale2 == "log") {
        log10(c(0.0001, 0.05))
      } else {c(0.0001, 0.05)},
      linetype = "dashed") +
      scale_x_continuous(
        limits = if (input$scale2 == "linear") c(0, 1) 
        else NULL) + # plot scale
      labs(title = paste("Knockout genes tested for", input$phenotype2), 
           x = if (input$scale2 == "log") {
             "log10(P-value)"
           } else {"P-value"},
           y = "Gene Symbol | Gene Accession ID") +
      theme_grey() + #background-grey
      theme(legend.position = "bottom",  #change legend into bottom
            plot.title = element_text(hjust = 0.5, face = "bold", size = 14) #set the title
      ) 
  })
  ###change the height of the plot1_all
  output$plot2_h <- renderUI({
    plotOutput("plot2", height = paste0(input$height_all2, "px"))
  })
  
  ###Bar chart Plot 2C
  output$plot2_bar <- renderPlot({
    ggplot(plot2_counts(), aes(x = significance_level,y = n, fill = significance_level)) +
      geom_col(width = 0.6) +
      geom_text(aes(label = n), vjust = -0.5, size = 5) +
      scale_fill_manual(
        name = "Statistical significance",
        values = c( "p < 0.0001" = "red",
                    "0.0001 <= p < 0.05" = "orange",
                    "Non-significant" = "blue")) +
      scale_y_continuous(expand = expansion(mult = c(0, 0.1))) +
      labs(title = paste("Number of Tests for", input$phenotype2),
           x = "Significance Group",
           y = "Number of Tests") +
      theme_minimal() +
      theme(legend.position = "bottom")
  })
  
  ###Output Plot2B: significant plot (plot2_sig)-----
  output$plot2_sig <- renderPlot({
    validate( #when no significant, it output sentence.
      need(nrow(selected_sig2()) > 0, "No significant genotypes found (p < 0.05)"))
    ggplot(selected_sig2(), aes(x = if (input$scale2 == "log") p_value_log else p_value,
                                y = label_g)) +
      geom_point(aes(color = significance_level)) +
      scale_color_manual(
        name = "Statistical significance",
        values = c("p < 0.0001" = "red",
                   "0.0001 <= p < 0.05" = "orange")) +
      scale_x_continuous(limits = if (input$scale2 == "linear") c(0, 0.05)
                         else NULL) +
      labs(title =paste("Significant Knockout Gene Results (p < 0.05) for", input$phenotype2), 
           x = if (input$scale2 == "log") {
             "log10(P-value)"
           } else {"P-value"},
           y = "Gene Symbol | Gene Accession ID") + 
      theme_minimal() + #background-white
      theme(legend.position = "bottom",
            plot.title = element_text(hjust = 0.5, face = "bold", size = 14)) #set the title
  })
  ###change the height of the plot_sig
  output$plot2_sig_h <- renderUI({
    plotOutput("plot2_sig", height = paste0(input$height_sig2, "px"))
  })
  
  ### select gene based on phenotype
  observeEvent(input$phenotype2,{
    genes <- sort(unique(data$label_g[data$label_p == input$phenotype2]))
    updateSelectInput(session,inputId = "gene2", choices = c("All", genes),selected = "All")
  })
  
  ### select allele based on gene
  observeEvent(list(input$phenotype2, input$gene2),{
    req(input$phenotype2, input$gene2)
    if (input$gene2 == "All"){
      alleles2 <- "All"
    }else{
      alleles2 <- sort(unique(data$allele_symbol[data$label_p ==input$phenotype2 & 
                                                   data$label_g == input$gene2]))
      alleles2 <- c("All", alleles2)
    }
    updateSelectInput(session, inputId = "allele2", 
                      choices = alleles2, selected = "All")
  })
  
  
  
  
  ##3.3 plot 3-------------------------------------
  ### Select reactive data--------
  selected_data3 <- reactive({
    req(input$strain)
    filter(data, strain_name ==input$strain)
  })
  
  ### Update Gene and Phenotype choices when Strain changes
  observeEvent(input$strain, {
    df <- selected_data3()
    # Gene choices
    updateSelectInput(session,
                      "selected_genes",
                      choices = sort(unique(df$gene_symbol)),
                      selected = character(0))
    
    # Phenotype choices
    phenotype_choices <- df %>%
      distinct(parameter_stable_id, label_p) %>%
      arrange(label_p)
    
    updateSelectInput(session,
                      "selected_phenotypes",
                      choices = setNames(
                        phenotype_choices$parameter_stable_id,
                        phenotype_choices$label_p),
                      selected = character(0)
    )
  })
  ### Update number of genes after manual selection
  observeEvent(input$selected_genes, {
    if (length(input$selected_genes) > 0) {
      updateNumericInput(session,"n_genes",
                         value = length(input$selected_genes))
    }
  })
  
  # Update number of phenotypes after manual selection
  observeEvent(input$selected_phenotypes, {
    if (length(input$selected_phenotypes) > 0) {
      updateNumericInput(session, "n_phenotypes",
                         value = length(input$selected_phenotypes))
    }
  })
  
  
  ### Prepare Gene-Phenotype matrix -------------
  
  plot3_matrix <- eventReactive(input$update_plot3,{ 
    df <- selected_data3()
    # Select genes
    if (length(input$selected_genes) > 0) {
      genes <- input$selected_genes} 
    else {
      genes <- df %>%
        group_by(gene_symbol) %>%
        summarise(n = n_distinct(parameter_stable_id), .groups = "drop") %>%
        arrange(desc(n)) %>%
        slice_head(n = input$n_genes) %>%
        pull(gene_symbol)
    }
    
    df <- filter(df, gene_symbol %in% genes) #extra those selected gene
    
    # Select phenotypes
    if (length(input$selected_phenotypes) > 0) {
      phenotypes <- input$selected_phenotypes} 
    else {
      phenotypes <- df %>%
        group_by(parameter_stable_id) %>%
        summarise(n = n_distinct(gene_symbol), .groups = "drop") %>%
        arrange(desc(n)) %>%
        slice_head(n = input$n_phenotypes) %>%
        pull(parameter_stable_id)
    }
    
    df <- filter(df, parameter_stable_id %in% phenotypes)
    
    #Aggregate p-values for repeated Gene-Phenotype combinations
    wide <- df %>%
      group_by(gene_symbol, parameter_stable_id) %>%
      summarise(p_value = if (input$aggregation_method == "min") {
        min(p_value)
      } else if (input$aggregation_method == "max") {
        max(p_value)
      } else {mean(p_value)},
      .groups = "drop") %>%
      complete(gene_symbol = genes, parameter_stable_id = phenotypes) %>%
      pivot_wider(names_from = parameter_stable_id, values_from = p_value)
    #Create matrix
    mat <- as.matrix(wide[, -1])
    rownames(mat) <- wide$gene_symbol
    mat
  }, ignoreNULL = FALSE)
  
  ###Gene clustering----
  plot3_clustering <- reactive({
    mat <- plot3_matrix()
    # Check data
    if (nrow(mat) < 2 || !any(!is.na(mat))) {
      return(list(
        cluster = FALSE,
        status = "Insufficient data for clustering."))
    }
    
    #Calculate gene distances
    gene_dist <- dist(mat, method = "euclidean")
    
    #Check whether all distances can be calculated
    if (all(is.finite(gene_dist))) {
      list(
        cluster = hclust(gene_dist, method = "complete"),
        status = "Hierarchical clustering was performed based on Euclidean distance with complete linkage.")
    } else {list(
      cluster = FALSE,
      status = "Hierarchical clustering could not be performed because some selected genes have no shared phenotype measurements. Heatmap displayed without clustering.")
    }
  })
  
  
  ###Output plot3 ---------------------------------------------
  output$plot3 <- renderImage({
    mat <- plot3_matrix()
    validate(need(any(!is.na(mat)),
                  "No P-value records are available for the selected Genes and Phenotypes."))
    
    validate(need(ncol(mat) >= 1,
                  "Not enough phenotypes for clustering."))
    
    # Hierarchical clustering
    gene_cluster <- plot3_clustering()$cluster
    
    col_labels <- data$label_p[match(colnames(mat), data$parameter_stable_id)]
    
    # Format p-values
    p_labels <- matrix(
      ifelse(is.na(mat), "",
             ifelse(mat == 0, "0.000",
                    ifelse(mat < 0.001, sprintf("%.2e", mat), sprintf("%.3f", mat)))),
      nrow = nrow(mat), dimnames = dimnames(mat)
    )
    
    # Adjust p-value label size
    number_size <- if (nrow(mat) <= 15) {10
    } else {7}
    
    # Create a temporary PNG file
    img_file <- tempfile(fileext = ".png")
    
    # Save heatmap to PNG
    pheatmap(
      mat,
      cluster_rows = gene_cluster,
      cluster_cols = TRUE,
      
      breaks = seq(0, 1, length.out = 101),
      
      labels_col = col_labels,
      na_col = "grey85",
      display_numbers = if (nrow(mat) <= 30) {
        p_labels
      } else {FALSE},
      
      main = "Gene Clustering Based on Phenotype P-values",
      fontsize = 16,
      fontsize_row = 10,
      fontsize_col = 8,
      fontsize_number = number_size,
      angle_col = 45,
      
      filename = img_file,
      width = 14,
      height = max(9, nrow(mat) * 0.25)
    )
    
    # Send PNG to shiny
    list(
      src = img_file,
      contentType = "image/png",
      width = "100%",
      alt = "Gene clustering heatmap"
    )
    
  }, deleteFile = TRUE)
  
  ###output status
  output$clustering_status <- renderText({plot3_clustering()$status})
}


# 4. Run Shiny ---------------------------------------------------

shinyApp(ui = ui, server = server)
















