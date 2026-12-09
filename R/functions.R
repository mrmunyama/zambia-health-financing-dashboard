# functions.R
# Purpose: Reusable chart and summary functions, shared by 02_charts.R and the dashboard.
# Requires: tidyverse and ggrepel to be loaded first.

zambia_blue <- "#1b6ca8"

# Line chart of one indicator: Zambia highlighted against eight peers ----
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
              colour = zambia_blue, linewidth = 1.2) +
    geom_text_repel(data = ends,
                    aes(x = year, y = value, label = iso3,
                        colour = iso3 == "ZMB"),
                    size = 3, direction = "y", hjust = 0, nudge_x = 0.5,
                    segment.colour = "grey80", max.overlaps = Inf) +
    scale_colour_manual(values = c("TRUE" = zambia_blue, "FALSE" = "grey40"),
                        guide = "none") +
    scale_x_continuous(limits = c(2000, max(d$year) + 3),
                       breaks = seq(2000, 2025, by = 5)) +
    labs(title    = paste0(title, ", ", min(d$year), "–", max(d$year)),
         subtitle = "Zambia (blue) compared with eight SADC countries (grey)",
         x        = "Year",
         y        = y_label) +
    theme_minimal()
}

# Sorted bar chart of one indicator in its latest year ----
bar_latest <- function(data, ind, title, x_label) {
  d      <- filter(data, indicator == ind)
  latest <- filter(d, year == max(year))

  ggplot(latest, aes(x = value, y = reorder(iso3, value),
                     fill = iso3 == "ZMB")) +
    geom_col() +
    geom_text(aes(label = paste0(round(value), "%")),
              hjust = -0.2, size = 3.5) +
    scale_fill_manual(values = c("TRUE" = zambia_blue, "FALSE" = "grey75"),
                      guide = "none") +
    scale_x_continuous(limits = c(0, max(latest$value) * 1.15)) +
    labs(title    = paste0(title, ", ", max(latest$year)),
         subtitle = "Zambia (blue) compared with eight SADC countries (grey)",
         x        = x_label,
         y        = NULL) +
    theme_minimal()
}

# Scatter: child mortality progress against donor dependence ----
scatter_progress <- function(data) {
  u5 <- filter(data, indicator == "u5mr", year %in% c(2000, 2024))
  u5 <- select(u5, iso3, year, value)
  u5 <- pivot_wider(u5, names_from = year, values_from = value,
                    names_prefix = "y")
  u5 <- mutate(u5, reduction = (y2000 - y2024) / y2000 * 100)

  ext <- filter(data, indicator == "ext_share")
  ext <- filter(ext, year == max(year))
  ext <- select(ext, iso3, ext_share = value)

  s <- left_join(u5, ext, by = "iso3")

  ggplot(s, aes(x = ext_share, y = reduction)) +
    geom_point(aes(colour = iso3 == "ZMB"), size = 3) +
    geom_text_repel(aes(label = iso3, colour = iso3 == "ZMB"), size = 3.5) +
    scale_colour_manual(values = c("TRUE" = zambia_blue, "FALSE" = "grey40"),
                        guide = "none") +
    labs(title    = "Child mortality progress and donor dependence",
         subtitle = "Each point is one country. Nine countries only: descriptive, not causal.",
         x        = "External share of health spending, 2023 (%)",
         y        = "Reduction in under-five mortality, 2000–2024 (%)") +
    theme_minimal()
}

# Zambia's latest value for one indicator, rounded ----
zmb_latest <- function(data, ind, digits = 0) {
  d <- filter(data, indicator == ind, iso3 == "ZMB")
  round(d$value[d$year == max(d$year)], digits)
}
