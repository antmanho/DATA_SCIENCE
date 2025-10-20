library(shiny)
library(ggplot2)
library(dplyr)
library(tidyr)

ui <- fluidPage(
  titlePanel("Predictions de Consommation"),
  tabsetPanel(
    # Onglet predictions RCP existant
    tabPanel(
      "Predictions RCP",
      sidebarLayout(
        sidebarPanel(
          selectInput("year_select", "Selectionner une annee :", choices = NULL),
          checkboxGroupInput(
            "scenarios",
            "Scenarios à afficher :",
            choices = c("RCP 2.6", "RCP 8.5"),
            selected = c("RCP 2.6", "RCP 8.5")
          )
        ),
        mainPanel(
          plotOutput("plot_regr")
        )
      )
    ),
    # Nouvel onglet : Somme annuelle
    tabPanel(
      "Somme Annuelle",
      plotOutput("plot_annual_sum")
    )
  )
)

server <- function(input, output, session) {
  df <- read.csv("./fusion_meteo_conso_with_days_transformed.csv", stringsAsFactors = FALSE)
  df_rcp <- read.csv("./combined_temperature_2025_2050.csv", stringsAsFactors = FALSE)
  
  # Convert population to numeric
  df$population <- as.numeric(df$population)
  df_rcp$population <- as.numeric(df_rcp$population)
  
  df$date <- as.Date(df$date)
  df_rcp$date <- as.Date(df_rcp$date)
  
  # Modele
  model <- lm(
    total_realise ~ poly(moyenne_temperature, 2) + dayduration + jour_semaine + population, data = df)
  
  # Predictions
  df_rcp$pred_rcp26 <- predict(model, newdata = data.frame(
    moyenne_temperature = df_rcp$Temp_rcp26,
    dayduration = df_rcp$duree_jour,
    jour_semaine = df_rcp$day_of_week,
    population = df_rcp$population
  ))
  
  df_rcp$pred_rcp85 <- predict(model, newdata = data.frame(
    moyenne_temperature = df_rcp$Temp_rcp85,
    dayduration = df_rcp$duree_jour,
    jour_semaine = df_rcp$day_of_week,
    population = df_rcp$population
  ))
  
  df_rcp$year <- format(df_rcp$date, "%Y")
  
  # Mise à jour de l'input pour le premier onglet
  observe({
    updateSelectInput(
      session,
      "year_select",
      choices = sort(unique(df_rcp$year)),
      selected = min(df_rcp$year)
    )
  })
  
  # Plot du premier onglet
  output$plot_regr <- renderPlot({
    req(input$year_select, input$scenarios)
    df_rcp_filtered <- subset(df_rcp, year == input$year_select)
    
    ggplot(df_rcp_filtered, aes(x = date)) +
      { if ("RCP 2.6" %in% input$scenarios) geom_line(aes(y = pred_rcp26, color = "RCP 2.6")) else NULL } +
      { if ("RCP 8.5" %in% input$scenarios) geom_line(aes(y = pred_rcp85, color = "RCP 8.5")) else NULL } +
      labs(
        title = paste("Predictions de la Consommation - Annee", input$year_select),
        x = "Date",
        y = "Consommation (MW)"
      ) +
      scale_color_manual(values = c("RCP 2.6" = "blue", "RCP 8.5" = "red")) +
      theme_minimal()
  })
  
  output$plot_annual_sum <- renderPlot({
    df_rcp_filtered <- df_rcp[df_rcp$year >= 2025 & df_rcp$year <= 2050, ]
    df_sum <- df_rcp_filtered %>%
      group_by(year) %>%
      summarise(
        sum_rcp26 = sum(pred_rcp26, na.rm = TRUE),
        sum_rcp85 = sum(pred_rcp85, na.rm = TRUE)
      ) %>%
      pivot_longer(
        cols = starts_with("sum_rcp"),
        names_to = "Scenario",
        values_to = "Sum_Consumption"
      ) %>%
      mutate(Scenario = ifelse(Scenario == "sum_rcp26", "RCP 2.6", "RCP 8.5"))
  
    ggplot(df_sum, aes(x = year, y = Sum_Consumption, fill = Scenario)) +
      geom_bar(stat = "identity", position = "dodge") +
      labs(
        title = "Somme Annuelle de la Consommation (2025-2050)",
        x = "Annee",
        y = "Somme de la Consommation (MWh)"
      ) +
      scale_fill_manual(values = c("RCP 2.6" = "blue", "RCP 8.5" = "red")) +
      theme_minimal()
  })
}

shinyApp(ui = ui, server = server)
