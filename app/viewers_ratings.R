draw_viewers_ratings_plot <- function(data) {
  
  plot <- data |> 
    filter_out(is.na(US_viewers)) |> 
    ggplot(aes(
      US_viewers,
      rating,
      color = n_votes,
      text = str_c(
        "Episode ", ep_ID, "\n",
        n_votes |> fmt_value(0), " votes\n",
        "Average rating: ", rating
      )
    )) +
    geom_point(aes(size = n_votes)) +
    scale_y_continuous(
      breaks = seq(0, 10, 2), limits = c(0, 10), expand = expansion(c(0, 0))
    ) +
    scale_color_viridis_c(
      direction = -1, guide = "legend", labels = ~fmt_value(., 0)
    ) +
    scale_size_area(labels = ~fmt_value(., 0)) +
    guides(
      color = guide_legend(reverse = TRUE),
      size = guide_legend(reverse = TRUE)
    ) +
    labs(
      x = "Number of US Viewers (in Millions)",
      y = "Rating",
      color = "Number of Votes",
      size = "Number of Votes"
    ) +
    theme_light()
  
  plot |> ggplotly(tooltip = "text") |> plotly_config() |> plotly_layout()
  
}

get_viewers_ratings_cor <- function(x, y, z) {
  
  map2(
    list(x, x, y),
    list(y, z, z),
    \(x, y) {cor.test(x, y) |> broom::tidy()}
  ) |> 
    list_rbind() |> 
    mutate(Variables = c(
      "US viewers and number of votes",
      "US viewers and episode ratings", 
      "Number of votes and episode ratings"
    )) |> 
    relocate(Variables) |> 
    select(Variables, estimate, p.value, starts_with("conf")) |> 
    rename(
      Estimate = estimate, p = p.value,
      `95% CI LL` = conf.low, `95% CI UL` = conf.high
    ) |> 
    gt() |> 
    fmt_number(2:last_col(), drop_leading_zero = TRUE) |>
    sub_values(
      columns = p, fn = \(x) x < .001, replacement = "< .001"
    ) |> 
    cols_align("right", "p") |> 
    make_gt_interactive()
  
}
