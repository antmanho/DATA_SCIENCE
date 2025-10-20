#!/bin/bash
Rscript -e "shiny::runApp('consoVSprod.R', host = '0.0.0.0', port = 3002)"
