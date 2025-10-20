#!/bin/bash
Rscript -e "shiny::runApp('ui.R', host = '0.0.0.0', port = 3838)"
