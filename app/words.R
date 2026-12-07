draw_lyrics_plot <- function(data) {
  
  plot <- data |> 
    mutate(
      season = season |> as_factor(),
      singer = fct_reorder(singer, n, .desc = TRUE),
    ) |> 
    ggplot(aes(
      season,
      n,
      color = singer,
      fill = singer,
      text = str_c(singer, "\nWords: ", n)
    )) +
    geom_col() +
    scale_y_continuous(expand = expansion(c(0, 0.05))) +
    scale_color_viridis_d() +
    scale_fill_viridis_d() +
    labs(
      x = "Season",
      y = "Number of Words Sung",
      color = "Singer",
      fill = "Singer"
    ) +
    theme_light()
  
  plot |> 
    ggplotly(tooltip = "text") |> 
    plotly_config() |> 
    plotly_layout(legend_clicks = FALSE)
  
}

write_lyrics_tbl <- function(data) {
  data |> 
    rename(words = n) |> 
    clean_col_names() |> 
    gt() |> 
    make_gt_interactive(page_size_default = 12)
}
