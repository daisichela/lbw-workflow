#!/usr/bin/env Rscript
suppressPackageStartupMessages({
  library(optparse)
  library(dplyr)
  library(purrr)
  library(mice)
  library(magrittr)
})

option_list <- list(
  make_option(c("--input"), type="character", help="Input CSV file"),
  make_option(c("--output"), type="character", default="results", help="Output directory"),
  make_option(c("--imputations"), type="integer", default=5, help="Number of imputations")
)

opt <- parse_args(OptionParser(option_list = option_list))

if (is.null(opt$input)) stop("ERROR: --input is required")
ir.create(opt$output, showWarnings = FALSE, recursive = TRUE)

cat("Reading:", opt$input, "\n")
data <- read.csv(opt$input, stringsAsFactors = TRUE)

data <- data %>% mutate(across(where(is.integer), as.numeric))

cat("Initializing mice...\n")
init <- mice(data, maxit = 0, printFlag = FALSE)
pred_matrix <- init$predictorMatrix

exclude_vars <- intersect(c("Birth_weight_binary","year","anc_group"), colnames(data))
if (length(exclude_vars) > 0) {
  pred_matrix[, exclude_vars] <- 0
}

cat("Running mice (m =", opt$imputations, ") ...\n")
imp <- mice(data, m = opt$imputations, maxit = 10, predictorMatrix = pred_matrix, printFlag = TRUE)

imputed_list <- mice::complete(imp, action = "all")

cat("Saving imputed datasets to:", opt$output, "\n")
purrr::walk2(imputed_list, seq_along(imputed_list),
             ~ write.csv(.x, file.path(opt$output, paste0("imputed_", .y, ".csv")),
                         row.names = FALSE))

cat("Done. Saved", length(imputed_list), "files.\n")
