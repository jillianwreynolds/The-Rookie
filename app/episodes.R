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

write_episode_titles_tbl <- function(input, output, data, stopwords) {
  
  episodes_tbl <- data |> select(season, episode, title)
  
  tbl <- episodes_tbl |> 
    separate_longer_delim(title, " ") |> 
    rename(word = title) |> 
    mutate(word = word |> str_remove(",")) |> 
    count(word, sort = TRUE) |> 
    anti_join(stopwords, join_by(word))
  
  data <- tbl |> 
    rename(episodes = n) |> 
    clean_col_names()
  
  if (input$show_episode_titles == 1) {
    
    word_col <- tbl |> pull(word) |> set_names()
    
    titles <- word_col |> 
      map(\(x) {
        pattern <- str_c("\\b", x, "\\b")
        episodes_tbl |>
          filter(str_detect(title, pattern)) |>
          titles_to_string() |>
          tibble(Titles = _)
      }) %>%
      list_rbind(names_to = "Word")
    
    gt <- data |> 
      left_join(titles, join_by(Word), relationship = "many-to-many") |> 
      gt() |> 
      cols_width("Word" ~ px(120), "Episodes" ~ px(95))
    
  } else {
    gt <- data |> gt()
  }
  
  gt |> make_gt_interactive(search = TRUE)
  
}

get_prod_code_diff_text <- function(data) {
  
  min <-data |> slice_min(diff)
  max <- data |> slice_max(diff)
  
  if (when_any(nrow(min) > 1, nrow(max) > 1)) {
    "{The text that goes here needs to be updated.}"
  } else {
    n_mismatches <- data |> nrow()
    mismatches <- glue("{n_mismatches} episodes have a production code different from the episode number")
    behind <- glue("Most behind: Episode {min$season}x{min$episode} (episode number \U2212 {abs(min$diff)} = production code)")
    
    ahead  <- glue("Most ahead:  Episode {max$season}x{max$episode} (episode number + {abs(max$diff)} = production code)")
    
    glue("{mismatches}<br><br>{behind}<br>{ahead}")
  }
  
}

write_prod_codes_tbl <- function(data) {
  data |> 
    rename(production_code = prod_code, difference = diff) |>
    clean_col_names() |>
    gt() |>
    fmt_date("Release Date", date_style = "m_day_year") |>
    cols_width(c("Season", "Episode") ~ px(100)) |> 
    make_gt_interactive(page_size_default = 13)
}

get_story_teleplay_text <- function(data) {
  
  n_mismatches <- data |> nrow()
  ep_titles    <- data |> titles_to_string()
  
  if (n_mismatches ==1 ) {
    verb_be <- "is"
    episodes <- "episdode"
    
  } else {
    verb_be <- "are"
    episodes <- str_c(episodes, "s")
  }
  
  text <- glue('There {verb_be} {n_mismatches} {episodes}—{ep_titles}—that had different people listed for story and teleplay in the list of episodes Wikipedia tables.') |> 
    str_replace("Wikipedia", '<a href="https://en.wikipedia.org/wiki/List_of_The_Rookie_episodes" target="blank">Wikipedia</a>') |> 
    HTML()
  
}

write_story_teleplay_tbl <- function(data) {
  
  data |> 
    select(season, episode, story, teleplay) |> 
    clean_col_names() |> 
    gt() |> 
    make_gt_interactive()
  
}
