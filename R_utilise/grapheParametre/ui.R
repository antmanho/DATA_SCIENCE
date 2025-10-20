library(shiny)

# Lire les donn      es au d      marrage de l'application
df <- read.csv("fusion_meteo_conso_with_days_transformed.csv", stringsAsFactors = FALSE)

# Convertir la colonne 'date' en format Date
df$date <- as.Date(df$date)

# Extraire l'ann      e        partir de la colonne 'date'
df$annee <- format(df$date, "%Y")

# Identifier les param      tres disponibles (colonnes commen      ant par 'moyenne_')
# Exclure 'date' et 'annee' des param      tres
parametres_meteo <- names(df)[grepl("^moyenne_", names(df))]
parametres_meteo <- c(parametres_meteo, "population", "dayduration")
parametres <- c(parametres_meteo, "total_realise")

parametres_jour_semaine <- c("Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi", "Dimanche")

# D      finir l'interface utilisateur (UI) de l'application
ui <- fluidPage(
  titlePanel("ParametreVSconsommation"),

  sidebarLayout(
    sidebarPanel(
      selectInput("annee", "Selectionnez l'annee:",
                  choices = sort(unique(df$annee)),
                  selected = sort(unique(df$annee), decreasing = TRUE)[1]),

      selectInput("parametres_meteo", "Selectionnez un des parametres",
                  choices = parametres_meteo,
                  selected = parametres_meteo[1]),

      checkboxInput("show_meteo", "Afficher le param ", value = TRUE),

      checkboxInput("show_conso", "Afficher la consommation", value = TRUE),

      selectInput("selected_days", "Selectionnez le jour de la semaine:",
                  choices = parametres_jour_semaine,
                  selected = parametres_jour_semaine[1]),

      checkboxInput("show_jour_semaine", "Afficher les jours de la semaine", value = TRUE)
    ),

    mainPanel(
      plotOutput("graphique")
    )
  )
)

server <- function(input, output) {

  # Filtrer les donn      es selon l'ann      e s      lectionn      e
  donnees_filtrees <- reactive({
    data <- subset(df, annee == input$annee)
    if (nrow(data) == 0) {
      showNotification("Aucune donn      e disponible pour l'ann      e s      lectionn      e.", type = "error")
    }
    data
  })
  # G      n      rer le graphique bas       sur les s      lections
   output$graphique <- renderPlot({

     # V      rifier et d      finir la locale
     if (Sys.info()[["sysname"]] == "Linux") {
       Sys.setlocale("LC_TIME", "fr_FR.UTF-8")  # Locale pour Linux
     } else {
       Sys.setlocale("LC_TIME", "French_France.1252")  # Locale pour Windows
     }

     data <- donnees_filtrees()

     # V      rifier si les donn      es sont vides
     if (nrow(data) == 0) {
       plot.new()
       title("Aucune donn      e disponible pour l'ann      e s      lectionn      e.")
       return()
     }

     # V      rifier si les param      tres m      t      o sont valides
     if (length(input$parametres_meteo) == 0 || all(is.na(data[, input$parametres_meteo]))) {
       plot.new()
       title("Aucun param      tre m      t      o valide s      lectionn      .")
       return()
     }

     # Pr      parer les limites de l'axe x
     x_range <- range(data$date, na.rm = TRUE)

     # Tracer le graphique m      t      o
     if (input$show_meteo) {
       y_meteo <- range(data[, input$parametres_meteo], na.rm = TRUE)

       if (y_meteo[1] == Inf || y_meteo[2] == -Inf) {
         plot.new()
         title("Les donn      es m      t      o s      lectionn      es ne contiennent pas de valeurs valides.")
         return()
       }

       plot(data$date, data[[input$parametres_meteo[1]]], type = "l",
            col = "blue", ylim = y_meteo,
            main = paste("Evolution des param VS consommation(mensuel)", input$annee),
            xlab = "Date", ylab = "Parametre choisi")

       if (length(input$parametres_meteo) > 1) {
         for (i in 2:length(input$parametres_meteo)) {
           lines(data$date, data[[input$parametres_meteo[i]]], col = rainbow(length(input$parametres_meteo))[i])
         }
       }
     }
     # Ajouter la consommation
        if (input$show_conso) {
          par(new = TRUE)
          y_conso <- range(data$total_realise, na.rm = TRUE)

          plot(data$date, data$total_realise, type = "l", col = "red", axes = FALSE, xlab = "", ylab = "",
               ylim = y_conso)
          axis(side = 4)
          mtext("Consommation", side = 4, line = 3)
        }

        # Ajouter des lignes verticales pour les jours s      lectionn      s
        if (input$show_jour_semaine) {
          days_map <- c("Dimanche" = 0, "Lundi" = 1, "Mardi" = 2, "Mercredi" = 3, "Jeudi" = 4, "Vendredi" = 5, "Samedi" = 6)
          for (day in input$selected_days) {
            wday <- days_map[day]
            dates <- data$date[as.POSIXlt(data$date)$wday == wday]
            abline(v = as.numeric(dates), col = rgb(0, 0, 1, alpha = 0.3), lwd = 2)
          }
        }

        # Ajouter une l      gende
        legend_labels <- c(input$parametres_meteo)
        legend_colors <- c("blue", rainbow(length(input$parametres_meteo) - 1))

        if (input$show_conso) {
          legend_labels <- c(legend_labels, "Consommation")
          legend_colors <- c(legend_colors, "red")
        }

        legend("topright", legend = legend_labels, col = legend_colors, lwd = 2, bg = "white")
      })
    }

    # Lancer l'application Shiny
    shinyApp(ui = ui, server = server)
