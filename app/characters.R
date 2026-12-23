write_words_by_chars_tbl <- function(input, output, data, filter_characters) {
  
  tbl <- data |> 
    filter(type == "dialogue") |> 
    filter_characters("all") |> 
    unite("character", c(sp3, sp4), remove = FALSE) |> 
    clean_chars_col()
  
  if (length(input$char_select) > 0) {
    tbl <- tbl |> filter(character %in% input$char_select)
  }
  
  if (length(input$char_select) == 0) {
    if (length(input$char_type_filter) == 1) {
      if ("main" %in% input$char_type_filter) {
        tbl <- tbl |> filter_characters("main")
      }
      if ("recurring" %in% input$char_type_filter) {
        tbl <- tbl |> filter_characters("recurring")
      }
    }
  }
  
  tbl <- tbl |> 
    group_by(sp3, sp4) |> 
    count(sort = TRUE) |> 
    ungroup() |> 
    mutate(across(
      where(is.character),
      \(x) x |> str_replace_all("_", " ") |> str_to_title()
    )) |> 
    rename("First Name" = sp3, "Last Name" = sp4, Words = n)
  
  tbl |> 
    gt() |> 
    fmt_number("Words", decimals = 0) |> 
    make_gt_interactive(search = TRUE, page_sizes = c(seq(10, 40, 10), 54))
  
}
draw_best_worst_eps_speakers_plot <- function(
    data, ratings, filter_characters
) {
  
  word_count <- data |>
    filter(type == "dialogue") |>
    group_by(season, episode) |>
    count() |>
    rename(total_words = n)
  
  tbl <- data |>
    filter(type == "dialogue") |>
    filter_characters("top6") |>
    left_join(ratings(), join_by(season, episode))
  
  highest <- tbl |>
    slice_max(rating)
  
  lowest <- tbl |>
    slice_min(rating)
  
  draw_plot <- function(tbl) {
    tbl |>
      group_by(sp4, season, episode) |>
      count() |>
      left_join(word_count, join_by(season, episode)) |>
      mutate(
        prop = n / total_words,
        episode = str_c(season, "x", episode),
        sp4 = sp4 |> str_to_title()
      ) |>
      ggplot(aes(episode, prop)) +
      geom_col(aes(fill = sp4), position = "dodge") +
      scale_y_continuous(
        expand = expansion(c(0, 0.05)),
        labels = \(x) format_percent(x, digits = 0)
      ) +
      scale_fill_viridis_d(end = 0.9, direction = -1) +
      labs(
        x = "Episode", y = "Proportion of Words", fill = "Character"
      ) +
      gg_theme
  }
  
  (draw_plot(highest) + labs(title = "Highest Rated")) +
    (draw_plot(lowest) + labs(title = "Lowest Rated")) +
    plot_layout(
      guides = "collect", axis_titles = "collect", axes = "collect_y"
    ) &
    coord_cartesian(ylim = c(0, 0.175)) &
    theme(plot.title = element_text(size = 17), legend.position = "bottom")
  
}
draw_chars_gender_plot <- function(data) {
  
  tbl <- data |> 
    filter_out(is.na(season)) |> 
    group_by(season, gender) |> 
    count(type) |> 
    mutate(
      season = season |> as_factor(),
      type = type |> str_to_title() |> fct_relevel(c("Main", "Recurring")),
      gender = gender |> 
        replace_when(
          gender == "F" ~ "Women",
          gender == "M" ~ "Men"
        ) |> 
        fct_rev()
    )
  
  p4 <- data |> 
    filter(type == "notable") |> 
    distinct() |> 
    group_by(gender) |> 
    count(type) |> 
    mutate(gender = gender |> 
             replace_when(
               gender == "F" ~ "Women",
               gender == "M" ~ "Men"
             ) |> 
             fct_rev()
    ) |> 
    ggplot(aes(gender, n, fill = gender)) +
    geom_col(width = 0.125) +
    scale_y_continuous(expand = expansion(c(0, 0.05))) +
    scale_fill_manual(
      values = c("Women" = "#440154FF", "Men" = "#1FA187FF"),
      guide = NULL
    ) +
    labs(title = "Notable", x = "Gender", y = "Number of Characters", fill = "Gender") +
    gg_theme
  
  map(
    list("Main", "Recurring", "Crossover"),
    \(x) tbl |> 
      filter(type == x) |> 
      ggplot(aes(season, n, fill = gender)) + 
      geom_col(position = "dodge") +
      scale_y_continuous(
        breaks = seq(0, 12, 2),
        expand = expansion(c(0, 0.05))
      ) +
      scale_x_discrete(drop = FALSE) +
      scale_fill_viridis_d(end = 0.6) +
      coord_cartesian(ylim = c(0, 12)) +
      labs(
        title = x,
        x = "Season",
        y = "Number of Characters",
        fill = "Gender"
      ) +
      gg_theme
  ) |> 
    reduce(`+`) +
    p4 +
    plot_layout(
      guides = "collect",
      axes = "keep",
      axis_titles = "collect_y"
    ) &
    theme(
      plot.title = element_text(size = 17)
    )
  
}
