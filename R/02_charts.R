# 02_charts.R
# Purpose: Build the dashboard charts from the tidy WHO dataset.

library(tidyverse)   # includes ggplot2, dplyr and readr

who <- read_csv("data/clean/who_sadc_health_long.csv")
u5mr <- filter(who, indicator == "u5mr")

ggplot(u5mr, aes(x = year, y = value))

ggplot(u5mr, aes(x = year, y = value)) +
  geom_line()
ggplot(u5mr, aes(x = year, y = value, colour = iso3)) +
  geom_line()

ggplot(u5mr, aes(x = year, y = value, colour = iso3)) +
  geom_line() +
  labs(title  = "Under-five mortality, 2000–2024",
       x      = "Year",
       y      = "Deaths per 1,000 live births",
       colour = "Country")

others <- filter(u5mr, iso3 != "ZMB")   # every country except Zambia
zambia <- filter(u5mr, iso3 == "ZMB")   # only Zambia


library(ggrepel)

ggplot() +
  geom_line(data = others,
            aes(x = year, y = value, group = iso3),
            colour = "grey75")

ggplot() +
  geom_line(data = others,
            aes(x = year, y = value, group = iso3),
            colour = "grey75") +
  geom_line(data = zambia,
            aes(x = year, y = value),
            colour = "#1b6ca8", linewidth = 1.2) +
  labs(title    = "Under-five mortality, 2000–2024",
       subtitle = "Zambia (blue) compared with eight SADC countries (grey)",
       x        = "Year",
       y        = "Deaths per 1,000 live births") +
  theme_minimal()


others_end <- filter(others, year == max(year))
zambia_end <- filter(zambia, year == max(year))

geom_text(data = others_end,
          aes(x = year, y = value, label = iso3),
          colour = "grey40", size = 3, hjust = 0, nudge_x = 0.3)


# Function: line chart of one indicator, Zambia highlighted against eight peers
highlight_chart <- function(data, ind, title, y_label) {
  
  d      <- filter(data, indicator == ind)
  others <- filter(d, iso3 != "ZMB")
  zambia <- filter(d, iso3 == "ZMB")
  ends   <- filter(group_by(d, iso3), year == max(year))
  
  ggplot() +
    geom_line(data = others,
              aes(x = year, y = value, group = iso3),
              colour = "grey75") +
    geom_line(data = zambia,
              aes(x = year, y = value),
              colour = "#1b6ca8", linewidth = 1.2) +
    geom_text_repel(data = ends,
                    aes(x = year, y = value, label = iso3,
                        colour = iso3 == "ZMB"),
                    size = 3, direction = "y", hjust = 0, nudge_x = 0.5,
                    segment.colour = "grey80",
                    max.overlaps = Inf) +
    scale_colour_manual(values = c("TRUE" = "#1b6ca8", "FALSE" = "grey40"),
                        guide = "none") +
    scale_x_continuous(limits = c(2000, max(d$year) + 3),
                       breaks = seq(2000, 2025, by = 5)) +
    labs(title    = title,
         subtitle = "Zambia (blue) compared with eight SADC countries (grey)",
         x        = "Year",
         y        = y_label) +
    theme_minimal()
}


highlight_chart(who,
                ind     = "mmr",
                title   = "Maternal mortality, 2000–2023",
                y_label = "Maternal deaths per 100,000 live births")


highlight_chart(who,
                ind     = "mmr",
                title   = "Maternal mortality, 2000–2023",
                y_label = "Maternal deaths per 100,000 live births")

highlight_chart(who,
                ind     = "hiv_prev",
                title   = "HIV Prevalence, 2000–2025",
                y_label = "% of adults aged 15–49 living with HIV")

highlight_chart(who,
                ind     = "dtp3",
                title   = "DTP3 immunisation, 2000–2025",
                y_label = "% of one-year-olds who received three doses")


highlight_chart(who,
                ind     = "stunting",
                title   = "Stunting, 2000–2024",
                y_label = "% of children under five who are stunted")


filter(who, iso3 == "ZMB",
       indicator %in% c("hiv_prev", "dtp3", "stunting", "mmr"),
       year %in% c(2000, 2023, 2024, 2025))



##FINANCIAL CHARTS
ext        <- filter(who, indicator == "ext_share")
ext_latest <- filter(ext, year == max(year))

ggplot(ext_latest, aes(x = value, y = iso3)) +
  geom_col()

ggplot(ext_latest, aes(x = value, y = reorder(iso3, value),
                       fill = iso3 == "ZMB")) +
  geom_col() +
  scale_fill_manual(values = c("TRUE" = "#1b6ca8", "FALSE" = "grey75"),
                    guide = "none")

ggplot(ext_latest, aes(x = value, y = reorder(iso3, value),
                       fill = iso3 == "ZMB")) +
  geom_col() +
  geom_text(aes(label = paste0(round(value), "%")),
            hjust = -0.2, size = 3.5) +
  scale_fill_manual(values = c("TRUE" = "#1b6ca8", "FALSE" = "grey75"),
                    guide = "none") +
  scale_x_continuous(limits = c(0, max(ext_latest$value) * 1.15)) +
  labs(title    = "External funding as a share of health spending, 2023",
       subtitle = "Zambia (blue) compared with eight SADC countries (grey)",
       x        = "% of current health expenditure from external sources",
       y        = NULL) +
  theme_minimal()