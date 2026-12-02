draw_rookie_boot_plot <- function(input, output, data, n_seasons) {
  
  plot <- data |> 
    ggplot(aes(x = season,fill = word)) +
    scale_x_continuous(breaks = 1:n_seasons) +
    scale_y_continuous(expand = expansion(c(0, 0.05))) +
    scale_fill_viridis_d(
      end = 0.6, labels = \(x) str_c('"', str_to_title(x), '"')
    ) +
    labs(x = "Season", fill = "Term")
  
  if (input$rookie_boot_plot_stat == "n") {
    plot <- plot + 
      geom_col(aes(y = n), position = "dodge") +
      geom_text(
        aes(y = n, label = n),
        position = position_dodge(0.9),
        vjust = -0.3,
        size = 13, size.unit = "pt"
      ) +
      labs(y = "Number of Uses")
  } else {
    plot <- plot + 
      geom_col(aes(y = mean), position = "dodge") +
      geom_text(
        aes(y = mean, label = mean |> fmt_value()),
        position = position_dodge(0.9),
        vjust = -0.3,
        size = 13, size.unit = "pt"
      ) +
      labs(y = "Average Uses per Episode")
  }
  
  plot + gg_theme + theme(legend.position = "right")
  
}

write_rookie_boot_tbl <- function(input, output, data) {
  
  tbl <- data |> 
    select(-number_of_episodes)
  
  if (input$rookie_boot_tbl_filter == "boot") {
    tbl <- tbl |> filter(word == "boot")
  }
  
  if (input$rookie_boot_tbl_filter == "rookie") {
    tbl <- tbl |> filter(word == "rookie")
  }
  
  tbl |> 
    rename(term = word, number_of_uses = n, average_per_episode = mean) |> 
    clean_col_names() |> 
    gt() |> 
    fmt_number(last_col()) |> 
    cols_align("center", "Season") |> 
    opt_interactive(
      use_sorting = TRUE
    )
  
}

write_rookie_boot_writers_tbl <- function(input, output, data) {
  
  writers <- data |>
    distinct(season, episode, .keep_all = TRUE) |>
    group_by(season) |>
    count(teleplay) |> 
    rename(n_episodes = n)
  
  tbl <- data |>
    filter_rookie_boot() |>
    group_by(season, word) |>
    count(teleplay, sort = TRUE) |>
    rename(n_uses = n) |> 
    left_join(writers, join_by(season, teleplay)) |>
    ungroup() |> 
    mutate(mean = n_uses / n_episodes) |> 
    arrange(season, teleplay, word)
  
  if (when_all(
    length(input$rookie_boot_writers_filter_season) > 0,
    length(input$rookie_boot_writers_filter_season) != 8
  )) {
    tbl <- tbl |> 
      filter(season %in% input$rookie_boot_writers_filter_season)
  }
  
  if (length(input$rookie_boot_writers_filter_term) == 1) {
    if (input$rookie_boot_writers_filter_term == 1) {
      tbl <- tbl |> filter(word == "boot")
    } else {
      tbl <- tbl |> filter(word == "rookie")
    }
  }
  
  if (length(input$rookie_boot_writers_filter_writer) > 0) {
    tbl <- tbl |> 
      filter(teleplay %in% input$rookie_boot_writers_filter_writer)
  }
  
  tbl |> 
    rename(
      term = word,
      writer = teleplay,
      number_of_uses_in_season = n_uses,
      average_per_episode = mean
    ) |> 
    clean_col_names() |> 
    rename(`Number of Episodes by Writer(s)` = `N Episodes`) |> 
    gt() |>
    fmt_number(last_col(), decimals = 2, drop_trailing_zeros = TRUE) |>
    cols_align("center", 1) |> 
    opt_interactive(
      use_sorting = TRUE,
      use_page_size_select = TRUE,
      page_size_values = c(5, seq(10, 40, 10)),
      pagination_type = "jump"
    )
  
}
