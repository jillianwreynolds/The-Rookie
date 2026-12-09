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

draw_police_titles_plot <- function(data) {
  
  plot <- data |> 
    unite("title", word1, word2, sep = " ") |> 
    mutate(
      season = season |> as_factor(),
      title = title |> str_trim() |> fct_reorder(n, .desc = TRUE)
    ) |> 
    ggplot(aes(
      season,
      n,
      fill = title,
      color = title,
      text = str_c(title, "\nn = ", n)
    )) +
    geom_col() +
    scale_color_viridis_d() +
    scale_fill_viridis_d() +
    scale_y_continuous(expand = expansion(c(0, 0.05))) +
    labs(
      x = "Season", y = "Number of Uses", color = "Title", fill = "Title"
    ) +
    theme_light()
  
  plot |> 
    ggplotly(tooltip = "text") |> 
    plotly_config() |> 
    plotly_layout(legend_clicks = FALSE)
  
}

write_police_titles_tbl <- function(data) {
  
  data |> 
    summarise(n = sum(n), .by = c(word1, word2)) |> 
    arrange(desc(n)) |> 
    rename_with(
      .cols = starts_with("w"), ~ str_replace(., "(\\d)", str_c(" ", "\\1"))
    ) |> 
    rename(number_of_uses = n) |> 
    clean_col_names() |> 
    gt() |> 
    make_gt_interactive(page_size_default = 12)
  
}

draw_call_signs_plot <- function(input, output, data) {
  
  data <- data |> 
    filter_out(incomplete == TRUE) |> 
    mutate(
      word2 = word2 |> replace_when(
        word2 == "Air" ~ "Airship",
        word2 == "L"   ~ "Lincoln"
      ),
      word1 = word1 |> replace_when(
        word2 %in% c("Adam", "Lincoln") ~ "7"
      )
    ) |> 
    count(season, pick(word1:word3)) |> 
    mutate(word1 = word1 |> replace_na("")) |> 
    unite("call_sign", word1, word2, word3, sep = "-", remove = FALSE) |> 
    arrange(word2, word3) |> 
    mutate(
      season = season |> as_factor(),
      call_sign = call_sign |> str_remove("^-") |> fct() |> fct_inorder(),
      unit_type = call_sign |> str_extract("[A-Za-z]+(?=-\\d)")
    )
    
  
  data1 <- data |> 
    filter(unit_type %in% c("Adam", "Lincoln")) |> 
    filter_out(unit_type == "Adam",    n < 3) |> 
    filter_out(unit_type == "Lincoln", n < 3)
  
  data2 <- data |> 
    filter_out(unit_type %in% c("Adam", "Lincoln"))
  
  base_plot <- function(data) {
    data |> 
      ggplot(aes(
        season,
        n,
        color = call_sign,
        fill  = call_sign,
        text  = str_c(call_sign, "\nn = ", n)
      )) + 
      geom_col() +
      scale_x_discrete(drop = FALSE) +
      scale_color_viridis_d() +
      scale_fill_viridis_d() +
      labs(
        x = "Season",
        y = "Number of Uses",
        color = "Call Sign",
        fill = "Call Sign"
      ) +
      theme_light() +
      facet_wrap(~unit_type) +
      gg_facet_strips(size = 10)
  }
  
  
  
  plot1 <- base_plot(data1) +
    scale_y_continuous(expand = expansion(c(0, 0.05)))
  
  plot2 <- base_plot(data2) +
    scale_y_continuous(breaks = seq(0, 12, 4), expand = expansion(c(0, 0.05)))
  
  if (input$call_signs_plot_unit_type == 1) {
    plot <- plot1
  } else {
    plot <- plot2
  }
  
  plot |> 
    ggplotly(tooltip = "text") |> 
    plotly_config() |> 
    plotly_layout(legend_clicks = FALSE, margin = list(b = 40))
  
}

write_call_signs_tbl <- function(data) {
  
  data |> 
    mutate(
      word2 = word2 |> replace_when(
        word2 == "Air" ~ "Airship",
        word2 == "L"   ~ "Lincoln"
      ),
      word1 = word1 |> replace_when(
        word2 %in% c("Adam", "Lincoln") ~ "7"
      )
    ) |> 
    count(pick(starts_with("w"))) |>
    mutate(word1 = word1 |> replace_na("")) |> 
    rename(
      division = word1, unit_type = word2, number = word3
    ) |>
    clean_col_names() |>
    gt() |> 
    make_gt_interactive(search = TRUE)
  
}

glue_call_signs_incomplete_text <- function(data) {
  
  data <- data |> filter(incomplete == TRUE)
  
  n <- data |> nrow()
  
  sign <- if (n == 1) "sign" else "signs"
  
  glue('{n} incomplete call {sign} ("7-Adam-")')
    # check for S9
  
}

glue_call_signs_word_letter_text <- function(data) {
  
  lincoln_df <- data |> filter(when_all(Lincoln != 0, L != 0))
  
  lincoln_writers <- lincoln_df |> pull(writer) |> str_flatten_comma(", and ")
  
  airship_df <- data |> filter(when_all(Airship != 0, Air != 0))
  
  airship_writers <- airship_df |> pull(writer) |> str_flatten_comma(", and ")
  
  lincoln_writers <- if (nrow(lincoln_df) != 0) lincoln_writers else "no writers"
  
  airship_writers <- if (nrow(airship_df) != 0) airship_writers else "no writers"
  
  lincoln <- glue('If the episode transcriptions accurately reflect whether characters said "Lincoln" or "L" in a call sign, and if the characters\' words accurately reflect the actors\' lines in the scripts, then some writers used "Lincoln," some writers used "L," and {lincoln_writers} used both.')
  
  airship <- glue('Making similar assumptions for "airship" and "air," some writers used one term more than the other, and {airship_writers} used both.')
  
  text <- str_c(lincoln, "<br><br>", airship)
  
  HTML(text)
  
}

write_call_signs_word_letter_tbl <- function(data) {
  
  data |> 
    clean_col_names() |> 
    gt() |> 
    make_gt_interactive()
  
}
