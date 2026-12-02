write_rookie_boot_writers_tbl <- function(input, output, data) {
 
  render_gt({
    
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
      rename(term = word, writer = teleplay, number_of_uses_in_season = n_uses, average_per_episode = mean) |> 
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
  })
   
}
