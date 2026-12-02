# plots -------------------------------------------------------------------

draw_ratings_stats_plot <- function(data) { 
  data |> 
    pivot_longer(2:last_col(), names_to = "stat", values_to = "value") |> 
    filter_out(stat == "sd") |> 
    ggplot(aes(season, value)) +
    geom_point(aes(color = fct_reorder2(stat, season, value))) +
    geom_line(
      aes(
        color = fct_reorder2(stat, season, value),
        linetype = fct_reorder2(stat, season, value)
      ),
      linewidth = 0.75,
      alpha     = 0.5
    ) +
    scale_x_continuous(breaks = 1:8, minor_breaks = NULL) +
    scale_y_continuous(breaks = seq(0, 10, 2), expand = expansion(c(0, 0))) +
    scale_color_viridis_d(end = 0.9, labels = \(x) x |> str_to_title()) +
    scale_linetype_manual(
      values = c(
        "max" = "solid", "q3" = "dotdash", "median" = "dashed",
        "mean" = "dotted", "q1" = "twodash", "min" = "longdash"
      ),
      labels = \(x) x |> str_to_title()
    ) +
    labs(
      x = "Season", y = "Rating", color = "Statistic", linetype = "Statistic"
    ) +
    coord_cartesian(ylim = c(0, 10)) +
    gg_theme
}
write_ratings_stats_tbl <- function(data) {
  
  data |> 
    mutate(
      season = season |> as.character()
    ) |> 
    relocate(max, .after = q3) |> 
    rename(minimum = min, maximum = max) |>
    clean_col_names() |> 
    rename(SD = Sd) |> 
    gt() |> 
    fmt_number(drop_trailing_zeros = FALSE) |> 
    cols_align("center", "Season") |> 
    cols_width(
      "Season" ~ px(90),
      c(starts_with("Q"), "Mean") ~ px(78),
      matches("^M(i|a|(ed))") ~ px(100),
      "SD" ~ px(75)
    ) |> 
    opt_interactive(
      use_pagination = FALSE,
      use_sorting = TRUE,
      use_highlight = TRUE
    )
  
}
