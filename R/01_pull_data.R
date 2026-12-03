# 01_pull_data.R
# Purpose: Download health outcome and financing indicators from the
#          WHO Global Health Observatory for nine SADC countries.
# Output:  data/raw/who_sadc_health.csv (raw, unedited)

# --- Load ---
library(jsonlite)
library(dplyr)
library(readr)

# --- Define ---
countries <- c("ZMB", "MWI", "ZWE", "MOZ", "TZA", "AGO", "BWA", "NAM", "ZAF")

indicators <- c(
  u5mr      = "MDG_0000000007",
  mmr       = "MDG_0000000026",
  hiv_prev  = "MDG_0000000029",
  dtp3      = "WHS4_100",
  stunting  = "NUTSTUNTINGPREV",
  che_pc    = "GHED_CHE_pc_US_SHA2011",
  ext_share = "GHED_EXTCHE_SHA2011",
  gov_share = "GHED_GGHE-DCHE_SHA2011"
)

# --- Fetch ---

# --- Save ---