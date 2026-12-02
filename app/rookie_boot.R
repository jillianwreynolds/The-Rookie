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
  
  tbl <- data
  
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
    rename(`Number of Episodes by Writer` = `N Episodes`) |> 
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

write_rookie_boot_writer_comp_tbl <- function(data) {
  
  tbl <- data |> 
    select(season:n_uses) |>
    pivot_wider(names_from = word, values_from = n_uses, values_fill = 0) |>
    mutate(
      more_boot = if_else(boot > rookie, 1, 0), 
      more_rookie = if_else(boot < rookie, 1, 0),
      equal = if_else(boot == rookie, 1, 0)
    ) |> 
    summarise(across(more_boot:last_col(), ~ sum(.)), .by = season) |> 
    # mutate(total = more_boot + more_rookie + equal) |> 
    rename_with(.cols = matches("_"), \(x) {
      x |> str_replace("(?<=_)(.+)", str_c('"', "\\1", '"'))
    }) |> 
    rename(equal_usage = equal) |> 
    clean_col_names()
    
  tbl |>   
    gt() |> 
    cols_align("center", 1) |> 
    opt_interactive(use_sorting = TRUE, use_pagination = FALSE)
  
}

draw_rookie_boot_writer_comp_plot <- function(data) {
  
  tbl <- data |> 
    select(season:n_uses) |>
    pivot_wider(names_from = word, values_from = n_uses, values_fill = 0) |>
    mutate(
      more_boot = if_else(boot > rookie, 1, 0), 
      more_rookie = if_else(boot < rookie, 1, 0),
      equal = if_else(boot == rookie, 1, 0)
    ) |> 
    summarise(across(more_boot:last_col(), ~ sum(.)), .by = season) |> 
    mutate(
      total = more_boot + more_rookie + equal,
      across(more_boot:equal, ~ . / total, .names = "{.col}_prop")
    ) |> 
    pivot_longer(ends_with("prop"), names_to = "col", values_to =  "value") |> 
    mutate(
      season = season |> as_factor(),
      col = col |> 
        str_remove("_prop") |> 
        str_replace("(?<=more_)(.+)", str_c('"', "\\1", '"')) |> 
        str_replace_all("_", " ") |> 
        str_to_title() |> 
        fct_relevel('More "Boot"', "Equal")
    )
  
  tbl |> 
    ggplot(aes(season, value, fill = col)) + 
    geom_col() + 
    scale_y_continuous(expand = expansion(c(0, 0))) +
    scale_fill_manual(values = c(
      'More "Boot"'   = "#440154FF",
      "Equal"         = "#FDE725FF",
      'More "Rookie"' = "#22A884FF"
    )) +
    labs(x = "Season", y = "Proportion of Writers", fill = "Usage") +
    gg_theme
  
  # coord_flip version
  # tbl <- data |> 
  #   select(season:n_uses) |>
  #   pivot_wider(names_from = word, values_from = n_uses, values_fill = 0) |>
  #   mutate(
  #     more_boot = if_else(boot > rookie, 1, 0), 
  #     more_rookie = if_else(boot < rookie, 1, 0),
  #     equal = if_else(boot == rookie, 1, 0)
  #   ) |> 
  #   summarise(across(more_boot:last_col(), ~ sum(.)), .by = season) |> 
  #   mutate(
  #     total = more_boot + more_rookie + equal,
  #     across(more_boot:equal, ~ . / total, .names = "{.col}_prop")
  #   ) |> 
  #   pivot_longer(ends_with("prop"), names_to = "col", values_to =  "value") |> 
  #   mutate(
  #     season = season |> as_factor() |> fct_rev(),
  #     col = col |> 
  #       str_remove("_prop") |> 
  #       str_replace("(?<=more_)(.+)", str_c('"', "\\1", '"')) |> 
  #       str_replace_all("_", " ") |> 
  #       str_to_title() |> 
  #       fct_relevel('More "Boot"', "Equal") |> 
  #       fct_rev()
  #   )
  # 
  # tbl |> 
  #   ggplot(aes(season, value, fill = col)) + 
  #   geom_col() + 
  #   scale_y_continuous(expand = expansion(c(0, 0))) +
    # scale_fill_manual(values = c(
    #   'More "Boot"'   = "#440154FF",
    #   "Equal"         = "#FDE725FF",
    #   'More "Rookie"' = "#22A884FF"
    # ), guide = guide_legend(reverse = TRUE)) +
  #   labs(x = "Season", y = "Proportion of Writers", fill = "Usage") +
  #   coord_flip() +
  #   gg_theme
  
}
