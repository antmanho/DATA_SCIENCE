#!/bin/bash
Rscript -e "shiny::runApp('modele.R', host = '0.0.0.0', port = 3001)"
