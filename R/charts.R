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

ends <- filter(u5mr, year == max(year))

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
  scale_x_continuous(limits = c(2000, 2027),
                     breaks = seq(2000, 2025, by = 5)) +
  labs(title    = "Under-five mortality, 2000–2024",
       subtitle = "Zambia (blue) compared with eight SADC countries (grey)",
       x        = "Year",
       y        = "Deaths per 1,000 live births") +
  theme_minimal()