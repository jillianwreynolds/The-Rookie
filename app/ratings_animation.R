draw_ratings_plot <- function(input, output, data) {
  
  tbl <- data |> 
    mutate(season = season |> as_factor())
  
  plot <- tbl |>   
    ggplot(aes(season, rating, fill = season)) +
    geom_violin() +
    scale_fill_viridis_d() +
    labs(x = "Season", y = "Rating", fill = "Season") +
    gg_theme
  
  if (input$full_rating_scale) {
    plot + scale_y_continuous(
      breaks = seq(0, 10, 1),
      minor_breaks = NULL,
      limits = c(0, 10),
      expand = expansion(c(0, 0))
    )
  } else {
    plot
  }
  
}

make_ratings_animation <- function(
    input, output, data, min_rating, max_rating
) {
  
  data <- data |> mutate(season = season |> as_factor())
  
  if (input$ratings_slider != 0) {
    data <- data |> filter(season == input$ratings_slider)
  }
  
  plot <- data |> 
    ggplot(aes(rating, n)) + 
    labs(x = "Rating", y = "Number of Episodes") +
    scale_y_continuous(expand = expansion(c(0, 0.05))) +
    gg_theme
  
  if(input$ratings_slider == 0) {
    plot <- plot + 
      geom_col(aes(fill = season)) +
      scale_fill_viridis_d() +
      labs(fill = "Season") +
      theme(
        legend.position = c(0.005, 0.995),
        legend.justification = c(0, 1)
      )
  }
  
  if (input$ratings_slider != 0) {
    plot <- plot + geom_col(fill = viridis[input$ratings_slider])
  }
  
  break_skip <- if (input$full_rating_scale2) 1 else 0.5
  
  if (input$full_rating_scale2) {
    plot <- plot + 
      scale_x_continuous(
        breaks = seq(0, 10, break_skip),
        expand = expansion(c(0, 0))
      ) +
      coord_cartesian(xlim = c(0, 10), ylim = c(0, 20)) +
      theme(plot.margin = margin(5.5, 10, 5.5, 5.5))
  } else {
    plot <- plot +
      scale_x_continuous(breaks = seq(0, 10, break_skip)) +
      coord_cartesian(xlim = c(min_rating(), max_rating()), ylim = c(0, 20))
  }
  
  plot
  
}

write_ratings_tbl <- function(input, output, data) {
  
  data |> 
    rename(average_rating = rating, number_of_votes = n_votes) |> 
    clean_col_names() |> 
    gt() |> 
    fmt_number("Average Rating", decimals = 1) |> 
    fmt_number("Number of Votes", decimals = 0) |>
    cols_width(
      "Season"  ~ px(95),
      "Episode" ~ px(95),
      "Average Rating"  ~ px(135),
      "Number of Votes" ~ px(145)
    ) |> 
    cols_align("center", 1:2) |> 
    opt_interactive(
      use_sorting = TRUE,
      use_search = TRUE,
      use_pagination = TRUE,
      use_page_size_select = TRUE,
      page_size_values = c(5, seq(10, 40, 10)),
      pagination_type = "jump"
    )
  
}
