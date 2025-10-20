library(shiny)
library(ggplot2)
library(reshape2) # Ajoute pour la matrice de correlation

# Lire les donnees
df <- read.csv("./fusion_meteo_conso_with_days_transformed.csv", stringsAsFactors = FALSE)
if (!inherits(df$date, "Date")) {
  df$date <- as.Date(df$date)
}
df$jour_semaine <- as.factor(df$jour_semaine)

all_years <- unique(format(df$date, "%Y"))

ui <- fluidPage(
  titlePanel("Analyse de la Consommation et Regression Lineaire"),
  sidebarLayout(
    sidebarPanel(
      helpText("Selectionnez un ou plusieurs parametres pour la regression."),
      checkboxGroupInput(
        inputId = "indep_var",
        label = "Parametres (Regression) :",
        choices = names(df)[!names(df) %in% c("date", "total_realise", "jour_semaine")],
        selected = names(df)[!names(df) %in% c("date", "total_realise", "jour_semaine")][1]
      ),
      checkboxInput(
        inputId = "include_jour_semaine",
        label = "Inclure les jours de la semaine",
        value = TRUE
      ),
      selectInput(
        inputId = "start_year",
        label = "Annee de debut d'entraînement :",
        choices = all_years,
        selected = min(all_years)
      ),
      selectInput(
        inputId = "end_year",
        label = "Annee de fin d'entraînement :",
        choices = all_years,
        selected = max(all_years)
      ),
      
      # Ajout des selections d'annee de test
      selectInput(
        inputId = "test_start_year",
        label = "Annee de debut de test :",
        choices = all_years,
        selected = min(all_years)
      ),
      selectInput(
        inputId = "test_end_year",
        label = "Annee de fin de test :",
        choices = all_years,
        selected = max(all_years)
      ),
      
      # Ajout de la selection de la methode de regression
      selectInput(
        inputId = "regression_method",
        label = "Methode de selection de modele :",
        choices = c("Avant" = "forward",
                    "Arriere" = "backward",
                    "Pas à pas" = "stepwise",
                    "Total" = "total"),
        selected = "total"
      ),
      
      uiOutput("regression_types"),
      hr(),
      helpText("La selection des annees et des variables modifie le modele.")
    ),
    mainPanel(
      tabsetPanel(
        tabPanel("Regression Lineaire",
                 h3("Resume du Modele"),
                 verbatimTextOutput("reg_summary")
        ),
        tabPanel("Graphiques des Residus",
                 h3("Graphique des Residus"),
                 plotOutput("residuals_plot")
        ),
        tabPanel("Consommation par Annee",
                 sidebarLayout(
                   sidebarPanel(
                     selectInput(
                       inputId = "selected_year",
                       label = "Selectionnez une annee :",
                       choices = all_years,
                       selected = min(all_years)
                     )
                   ),
                   mainPanel(
                     plotOutput("consumption_plot")
                   )
                 )
        ),
        tabPanel("Conso vs Parametre",
                 h3("Selection d'un parametre"),
                 selectInput(
                   inputId = "param_scatter",
                   label = "Parametre à afficher :",
                   choices = names(df)[!names(df) %in% c("date","total_realise","jour_semaine")],
                   selected = names(df)[!names(df) %in% c("date","total_realise","jour_semaine")][1]
                 ),
                 selectInput(
                   inputId = "reg_type_scatter",
                   label = "Type de regression :",
                   choices = c("Lineaire" = "linear", "Polynomiale" = "poly"),
                   selected = "linear"
                 ),
                 plotOutput("conso_vs_param_plot")
        ),
        # Nouvelle page pour la matrice de correlation
        tabPanel("Matrice de Correlation",
                 h3("Matrice de Correlation"),
                 plotOutput("correlation_matrix")
        )
      )
    )
  )
)

server <- function(input, output) {
  # Interface dynamique pour choisir le type de regression (lineaire ou poly)
  output$regression_types <- renderUI({
    req(input$indep_var)
    lapply(input$indep_var, function(var) {
      radioButtons(
        inputId = paste0("type_", var),
        label = paste("Type de regression pour", var, ":"),
        choices = c("Lineaire" = "linear", "Polynomiale (degre 2)" = "poly"),
        selected = "linear",
        inline = TRUE
      )
    })
  })
  
  # Filtrer et recalculer le modele selon le choix des annees et variables et methode
  regression_result <- reactive({
    req(input$start_year, input$end_year, input$indep_var, input$regression_method)
    start_yr <- as.numeric(input$start_year)
    end_yr <- as.numeric(input$end_year)
    
    df_train <- subset(df, as.numeric(format(date, "%Y")) >= start_yr &
                           as.numeric(format(date, "%Y")) <= end_yr)
    
    terms <- c()
    for (var in input$indep_var) {
      type_id <- paste0("type_", var)
      if (is.null(input[[type_id]])) {
        req(FALSE)  # Trigger a reactive dependency error if type is not selected
      }
      if (input[[type_id]] == "poly") {
        terms <- c(terms, paste0("poly(`", var, "`, 2)"))
      } else {
        terms <- c(terms, paste0("`", var, "`"))
      }
    }
    continuous_terms <- paste(terms, collapse = " + ")
    
    if (input$include_jour_semaine) {
      formula_str <- paste("`total_realise` ~", continuous_terms, "+ `jour_semaine`")
    } else {
      formula_str <- paste("`total_realise` ~", continuous_terms)
    }
    
    # Creer le modele initial
    initial_model <- lm(as.formula(formula_str), data = df_train)
    
    # Appliquer la methode de selection de modele
    method <- input$regression_method
    final_model <- switch(method,
                          "forward" = step(initial_model, direction = "forward", scope = list(lower = ~1, upper = as.formula(formula_str))),
                          "backward" = step(initial_model, direction = "backward"),
                          "stepwise" = step(initial_model, direction = "both"),
                          "total" = initial_model)
    final_model
  })
  
  output$reg_summary <- renderPrint({
    req(regression_result())
    model_train <- regression_result()
    summary_train <- summary(model_train)
    
    # R² sur le set d'entraînement
    R2_train <- summary_train$r.squared
    
    # R² sur l'ensemble du jeu de donnees
    preds_full <- predict(model_train, newdata = df)
    R2_full <- cor(df$total_realise, preds_full)^2
    
    # R² sur le set de test
    test_start_yr <- as.numeric(input$test_start_year)
    test_end_yr <- as.numeric(input$test_end_year)
    df_test <- subset(df, as.numeric(format(date, "%Y")) >= test_start_yr &
                           as.numeric(format(date, "%Y")) <= test_end_yr)
    preds_test <- predict(model_train, newdata = df_test)
    R2_test <- cor(df_test$total_realise, preds_test)^2
    
    # Afficher le resume du modele entraîne
    print(summary_train)
    
    # Afficher les R²
    cat("\n------------------------------\n")
    cat("R² sur le set d'entraînement :", round(R2_train, 4), "\n")
    cat("R² sur l'ensemble du jeu de donnees :", round(R2_full, 4), "\n")
    cat("R² sur le set de test :", round(R2_test, 4), "\n")
  })
  
  # Graphique des residus
  output$residuals_plot <- renderPlot({
    model <- regression_result()
    req(model)
    res <- residuals(model)
    fit <- fitted(model)
    df_res <- data.frame(fit, res)
    ggplot(df_res, aes(x = fit, y = res)) +
      geom_point(color = "blue") +
      geom_hline(yintercept = 0, linetype = "dashed", color = "red") +
      labs(title = "Graphique des Residus", x = "Valeurs ajustees", y = "Residus") +
      theme_minimal()
  })
  
  # Graphique de la consommation par annee (on inclut la formule en sous-titre)
  output$consumption_plot <- renderPlot({
    req(input$selected_year, regression_result())
    df_filtered <- subset(df, format(date, "%Y") == input$selected_year)
    
    # Reconstruire le même modele pour df_filtered
    terms <- c()
    for (var in input$indep_var) {
      type_id <- paste0("type_", var)
      if (input[[type_id]] == "poly") {
        terms <- c(terms, paste0("poly(`", var, "`, 2)"))
      } else {
        terms <- c(terms, paste0("`", var, "`"))
      }
    }
    continuous_terms <- paste(terms, collapse = " + ")
    if (input$include_jour_semaine) {
      formula_str <- paste("`total_realise` ~", continuous_terms, "+ `jour_semaine`")
    } else {
      formula_str <- paste("`total_realise` ~", continuous_terms)
    }
    
    model_filtered <- lm(as.formula(formula_str), data = df_filtered)
    df_filtered$predicted <- predict(model_filtered, newdata = df_filtered)
    
    ggplot(df_filtered, aes(x = date)) +
      geom_area(aes(y = total_realise), fill = "skyblue", alpha = 0.5) +
      geom_line(aes(y = total_realise, color = "Reel")) +
      geom_line(aes(y = predicted, color = "Predit")) +
      labs(
        title = paste("Consommation en", input$selected_year),
        subtitle = formula_str,  # Indique le modele utilise
        x = "Date", y = "Consommation"
      ) +
      scale_color_manual(name = "Legende", values = c("Reel" = "blue", "Predit" = "red")) +
      ylim(0, max(df_filtered$total_realise, df_filtered$predicted, na.rm = TRUE)) +
      theme_minimal()
  })
  
  # Graphique Conso vs Parametre
  output$conso_vs_param_plot <- renderPlot({
    req(input$param_scatter, input$reg_type_scatter)
    var <- input$param_scatter
    
    # Determiner le type de regression choisi
    reg_type <- input$reg_type_scatter
    
    # Construire la formule pour la variable
    formula_str <- if (reg_type == "poly") {
      paste("`total_realise` ~ poly(`", var, "`, 2)", sep = "")
    } else {
      paste("`total_realise` ~ `", var, "`", sep = "")
    }
    
    model_temp <- lm(as.formula(formula_str), data = df)
    
    # Generer les predictions
    x_seq <- seq(min(df[[var]], na.rm = TRUE), max(df[[var]], na.rm = TRUE), length.out = 100)
    pred_df <- data.frame(x_seq = x_seq)
    names(pred_df)[1] <- var
    pred_df$y_pred <- predict(model_temp, newdata = pred_df)
    
    # Plot
    ggplot(df, aes_string(x = var, y = "total_realise")) +
      geom_point(color = "blue") +
      geom_line(data = pred_df, aes_string(x = var, y = "y_pred"), color = "red", linewidth = 1) +
      labs(title = paste("total_realise vs", var),
           x = var, y = "total_realise") +
      theme_minimal()
  })
  
  # Nouvelle fonctionnalite: Matrice de Correlation (deplacee dans le nouvel onglet)
  output$correlation_matrix <- renderPlot({
    numeric_df <- df[, sapply(df, is.numeric)]
    correlation_matrix <- cor(numeric_df, use = "complete.obs")
    melted_corr <- melt(correlation_matrix)
    ggplot(data = melted_corr, aes(x = Var1, y = Var2, fill = value)) +
      geom_tile() +
      geom_text(aes(label = sprintf("%.1f%%", value * 100)), color = "black", size = 3) +
      scale_fill_gradient2(low = "blue", high = "red", mid = "white",
                           midpoint = 0, limit = c(-1,1), space = "Lab",
                           name="Correlation") +
      theme_minimal() +
      theme(axis.text.x = element_text(angle = 45, vjust = 1,
                                       size = 10, hjust = 1)) +
      coord_fixed()
  })
}

shinyApp(ui = ui, server = server)
