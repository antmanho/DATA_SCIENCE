library(shiny)
library(ggplot2)
library(dplyr)
library(tidyr)

# Charger les données
production_data <- read.csv("prod-national.csv")
consumption_data <- read.csv("Consommation-annuelle-brute.csv")

# Préparer les données
colnames(consumption_data) <- c("Annee", "Consommation_brute", "Consommation_corrigee", "Statut")
merged_data <- merge(production_data, consumption_data, by = "Annee")

# Conversion des consommations en TWh
merged_data <- merged_data %>%
  mutate(
    Consommation_brute_TWh = Consommation_brute / 1000,
    Consommation_corrigee_TWh = Consommation_corrigee / 1000
  )

comparison_data <- merged_data %>%
  select(Annee, Production.totale..TWh., Consommation_brute_TWh, Consommation_corrigee_TWh) %>%
  pivot_longer(cols = -Annee, names_to = "Type", values_to = "Valeur")

# Interface utilisateur
ui <- fluidPage(
  titlePanel("Analyse Production et Consommation"),
  sidebarLayout(
    sidebarPanel(
      selectInput("yearInputProd", "Choisir une année:", choices = unique(merged_data$Annee))
    ),
    mainPanel(
      tabsetPanel(
        tabPanel("Consommation Brute vs Corrigée",
                 plotOutput("consumptionBarChart", width = "100%")),
        tabPanel("Comparaison avec Production",
                 plotOutput("comparisonBarChart", width = "100%"))
      )
    )
  )
)

# Serveur
server <- function(input, output) {
  output$consumptionBarChart <- renderPlot({
    data_filtered <- merged_data %>% filter(Annee == input$yearInputProd)

    if (nrow(data_filtered) == 0) {
      ggplot() +
        geom_text(aes(0.5, 0.5, label = "Aucune donnée disponible pour l'année sélectionnée.")) +
        theme_void()
    } else {
      ggplot(data_filtered) +
        geom_bar(aes(x = "Consommation Brute", y = Consommation_brute_TWh), stat = "identity", fill = "blue") +
        geom_bar(aes(x = "Consommation Corrigee", y = Consommation_corrigee_TWh), stat = "identity", fill = "green") +
        theme_minimal() +
        labs(title = "Comparaison Consommation Brute et Corrigée en TWh",
             y = "Consommation (TWh)", x = "")
    }
  })

  output$comparisonBarChart <- renderPlot({
    data_filtered <- comparison_data %>% filter(Annee == input$yearInputProd)

    ggplot(data_filtered, aes(x = Type, y = Valeur, fill = Type)) +
      geom_bar(stat = "identity", position = "dodge") +
      theme_minimal() +
      labs(title = "Production vs Consommation en TWh",
           y = "Valeur (TWh)", x = "") +
      scale_fill_brewer(palette = "Set1")
  })
}

# Lancer l'application
shinyApp(ui = ui, server = server)
