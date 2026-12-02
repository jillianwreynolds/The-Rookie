draw_top6_plot <- function(input, output, data) {
  
  data <- data |> 
    mutate(
      season = season |> as_factor(),
      sp4 = sp4 |> str_to_title()
    )
  
  if (input$word_stat == "n") {
    plot <- data |>
      ggplot(aes(
        season, n, group = sp4,
        text = str_c(
          sp4,
          "\nSeason: ", season,
          "\nWords: ", fmt_value(n, 0)
        )
      )) +
      geom_line(
        aes(y = n, color = fct_reorder2(sp4, season, n)),
        linewidth = 0.625
      ) +
      scale_y_continuous(
        labels = \(x) fmt_value(x, 0)
      ) +
      labs(y = "Number of Words")
  }
  
  if (input$word_stat == "prop") {
    plot <- data |>
      ggplot(aes(
        season, prop, group = sp4,
        text = str_c(
          sp4,
          "\nSeason ", season, 
          "\n", format_percent(prop)
        ))) +
      geom_line(
        aes(color = fct_reorder2(sp4, season, prop)),
        linewidth = 0.625
      ) +
      labs(y = "Proportion of Words") +
      coord_cartesian(ylim = c(0, NA)) +
      scale_y_continuous(
        expand = expansion(c(0, 0.05)), labels = \(x) format_percent(x, 0)
      )
  }
  
  plot <- plot +
    scale_color_viridis_d(end = 0.9) +
    labs(
      x = "Season",
      color = "Character"
    ) +
    theme_light()
  
  plot |> 
    ggplotly(tooltip = "text") |>
    config(displaylogo = FALSE, displayModeBar = FALSE) |>
    plotly_layout(dragmode = FALSE) |>
    htmlwidgets::onRender(
      "function(el) { Plotly.restyle(el, {'line.width': 1.5}); }"
    )
  
}


write_top6_summary_stats_tbl <- function(input, output, data) {
  
  render_gt({
    
    tbl <- data |> 
      group_by(sp4, season, episode) |> 
      count() |> 
      ungroup()
    
    tbl <- tbl |> 
      group_by(sp4, season) |> 
      summarise(
        min  = min(n),
        max  = max(n),
        mean = mean(n),
        sd   = sd(n),
        .groups = "drop"
      ) |> 
      mutate(sp4 = sp4 |> str_to_title())
    
    if (length(input$filter_top6_stats_tbl) != 0) {
      tbl <- tbl |> filter(sp4 %in% input$filter_top6_stats_tbl)
    }
    
    tbl <- tbl |> 
      rename(Character = sp4, minimum = min, maximum = max) |> 
      clean_col_names() |> 
      rename(SD = Sd)
    
    gt <- tbl |> 
      gt() |> 
      fmt_number(c("Mean", "SD"), drop_trailing_zeros = FALSE)
    
    gt |>
      opt_interactive(
        use_sorting = TRUE,
        use_highlight = TRUE,
        page_size_default = 10,
        use_page_size_select = TRUE,
        page_size_values = c(10, seq(16, 40, 8), 47)
      )
    
  })
  
}
