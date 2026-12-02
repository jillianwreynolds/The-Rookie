write_episodes_tbl <- function(input, output, data) {
  
  tbl <- data |> 
    select(season, episode, title)
  
  if (length(input$filter_season) > 0) {
    tbl <- tbl |> filter(season %in% input$filter_season)
  }
  
  tbl |> 
    rename_with(str_to_title) |> 
    gt() |> 
    cols_width("Season" ~ px(100), "Episode" ~ px(100)) |> 
    cols_align("center", 1:2) |> 
    make_gt_interactive(search = TRUE)
  
}

write_series_stats_tbl <- function(input, output, n_episodes, n_words) {
  
  n_episodes <- n_episodes() |> rename(episodes = n)
  n_words    <- n_words()    |> rename(words = n)
  
  left_join(n_episodes, n_words, join_by(season)) |> 
    mutate(average = (words / episodes)) |> 
    rename(`Average Words per Episode` = average) |> 
    clean_col_names() |> 
    gt() |> 
    fmt_number(3, decimals = 0) |> 
    fmt_number(4, decimals = 2) |> 
    cols_align("center", 1:2) |> 
    cols_width(
      "Season" ~ px(100), "Episodes" ~ px(100), "Words" ~ px(100)
    ) |> 
    make_gt_interactive()
  
}
