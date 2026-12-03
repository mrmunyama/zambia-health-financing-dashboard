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

##Under 5 mortality
url <- paste0("https://ghoapi.azureedge.net/api/", indicators["u5mr"])
response <- fromJSON(url)
u5mr_all <- response$value
u5mr_zambia <- filter(u5mr_all,
                      SpatialDim == "ZMB",
                      Dim1 == "SEX_BTSX",
                      Dim3 == "WEALTHQUINTILE_TOTL")

u5mr_sadc <- filter(u5mr_all,
                    SpatialDim %in% countries,
                    Dim1 == "SEX_BTSX",
                    Dim3 == "WEALTHQUINTILE_TOTL")


##Define code for easy fetch

fetch_who <- function(code) {
  url      <- paste0("https://ghoapi.azureedge.net/api/", code)
  response <- fromJSON(url)
  data     <- response$value
  filter(data, SpatialDim %in% countries)
}

##Martenal mortality

mmr_raw <- fetch_who(indicators["mmr"])

count(mmr_raw, Dim1)
count(mmr_raw, Dim2)
count(mmr_raw, Dim3)
count(mmr_raw, SpatialDim)


# Function: inspect the breakdowns and year coverage of a fetched indicator
check_indicator <- function(data) {
  print(count(data, Dim1))
  print(count(data, Dim2))
  print(count(data, Dim3))
  print(summarise(group_by(data, SpatialDim),
                  first_year = min(TimeDim),
                  last_year  = max(TimeDim),
                  n_rows     = n()))
}


##UNDER 5 MORTALITY
u5mr_raw <- fetch_who(indicators["u5mr"])
u5mr     <- filter(u5mr_raw, Dim1 == "SEX_BTSX", Dim3 == "WEALTHQUINTILE_TOTL")

##HIV PREVELANCE
hiv_raw <- fetch_who(indicators["hiv_prev"])
check_indicator(hiv_raw)


##IMMUNISATION
dtp3_raw<- fetch_who(indicators["dtp3"])
check_indicator(dtp3_raw)

##stunting
stunting_raw <- fetch_who(indicators["stunting"])
check_indicator(stunting_raw)

stunting_raw <- filter(stunting_raw,
                       SpatialDim %in% countries,
                      Dim1 == "SEX_BTSX"
                     )
stunting <- filter(stunting_raw, Dim1 == "SEX_BTSX")
##che_pc
che_pc_raw <- fetch_who(indicators["che_pc"])
check_indicator(che_pc_raw)

##Ext_share
ext_share_raw <- fetch_who(indicators["ext_share"])
check_indicator(ext_share)

##Gov_share
gov_share_raw <- fetch_who(indicators["gov_share"])
check_indicator(gov_share_raw)

##LONG FORMAT FUNCTION

tidy_indicator <- function(data, name) {
  data <- select(data, SpatialDim, TimeDim, NumericValue)
  data <- rename(data, iso3 = SpatialDim, year = TimeDim, value = NumericValue)
  mutate(data, indicator = name)
}

who_long <- bind_rows(
  tidy_indicator(u5mr,          "u5mr"),
  tidy_indicator(mmr_raw,       "mmr"),
  tidy_indicator(hiv_raw,       "hiv_prev"),
  tidy_indicator(dtp3_raw,      "dtp3"),
  tidy_indicator(stunting,      "stunting"),
  tidy_indicator(che_pc_raw,    "che_pc"),
  tidy_indicator(ext_share_raw, "ext_share"),
  tidy_indicator(gov_share_raw, "gov_share")
)

who_long <- filter(who_long, year >= 2000)

# --- Save ---
write_csv(who_long, "data/clean/who_sadc_health_long.csv")

message("Saved ", nrow(who_long), " rows | ",
        length(unique(who_long$iso3)), " countries | ",
        length(unique(who_long$indicator)), " indicators")
