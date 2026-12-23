write_sentiment_lexicons_tbl <- function(input, output, afinn, bing, nrc) {
  
  afinn <- afinn() |> select(-sentiment_afinn)
  
  data <- bind_rows(afinn, bing(), nrc()) |> count(sentiment)
  
  tbl <- data |>
    mutate(
      afinn = if_else(sentiment %in% afinn$sentiment,  TRUE, FALSE),
      bing  = if_else(sentiment %in% bing()$sentiment, TRUE, FALSE),
      nrc   = if_else(sentiment %in% nrc()$sentiment,  TRUE, FALSE)
    )
  
  selection <- input$sentiment_lexicons_tbl_select
  
  if (length(selection) %in% c(0, 3)) {
    
  } else if (length(selection) == 1) {
    if ("afinn" %in% selection) {
      tbl <- tbl |> filter(afinn == TRUE)
    }
    if ("bing" %in% selection) {
      tbl <- tbl |> filter(bing == TRUE)
    }
    if ("nrc" %in% selection) {
      tbl <- tbl |> filter(nrc == TRUE)
    }
  } else if (length(selection) == 2) {
    if (all(c("afinn", "bing") %in% selection)) {
      tbl <- tbl |> filter(when_any(afinn == TRUE, bing == TRUE))
    }
    if (all(c("afinn", "nrc") %in% selection)) {
      tbl <- tbl |> filter(when_any(afinn == TRUE, nrc == TRUE))
    }
    if (all(c("bing", "nrc") %in% selection)) {
      tbl <- tbl |> filter(when_any(bing == TRUE, nrc == TRUE))
    }
  }
  
  n_rows <- if (when_all(length(selection) == 1, "afinn" %in% selection)) {
    11
  } else if (when_all(
    length(selection) == 2, all(c("afinn", "bing") %in% selection)
  )) {
    13
  } else {
    10
  }
  
  tbl |> 
    gt() |> 
    make_gt_interactive(
      page_size_default = n_rows, page_sizes = c(seq(5, 15, 5), 21)
    )
  
}

write_character_sentiment_tbl <- function(
    input, top6_data, stopwords_data, afinn, bing, nrc
) {
  
  lexicon <- switch(
    input$character_sentiment_tbl_select_lexicon,
    "afinn" = afinn() |> select(-sentiment_afinn),
    "bing"  = bing(),
    "nrc"   = nrc()
  )
  
  data <- top6_data() |> 
    select(season, episode, word, sp3, sp4) |> 
    mutate(sp4 = sp4 |> str_to_title()) |> 
    anti_join(stopwords_data, join_by(word))
  
  if(length(input$character_sentiment_tbl_char_select) != 0)
    data <- data |> 
    filter(sp4 %in% input$character_sentiment_tbl_char_select)
  
  # Group data if more than 1 character is selected
  if (length(input$character_sentiment_tbl_char_select) > 1) {
    data <- data |> group_by(sp4)
  }
  
  count_sentiments <- data |> 
    count(word) |> 
    left_join(lexicon, join_by(word), relationship = "many-to-many") |> 
    count(sentiment)
  
  stats <- count_sentiments |> 
    mutate(total = sum(n), prop = n / total) |> 
    select(-total)
  
  # Filter by sentiment
  if (length(input$character_sentiment_tbl_filter_sentiment) != 0) {
    if ("NA" %in% input$character_sentiment_tbl_filter_sentiment) {
      stats <- stats |> 
        filter(when_any(
          sentiment %in% input$character_sentiment_tbl_filter_sentiment,
          is.na(sentiment)
        ))
    } else {
      stats <- stats |> 
        filter(sentiment %in% input$character_sentiment_tbl_filter_sentiment)
    }
  }
  
  if (!input$character_sentiment_tbl_group) {
    stats <- stats |> ungroup()
  }
  
  gt <- stats |> 
    gt() |> 
    fmt_number(n, decimals = 0) |> 
    fmt_percent(prop)
  
  # Default page size depending on whether data is grouped
  
  if (input$character_sentiment_tbl_group) {  # when data is grouped
    page_size_values <- 1:6
    if (length(input$character_sentiment_tbl_char_select) == 0) {
      n_rows <- 11
    } else if (input$character_sentiment_tbl_select_lexicon == "bing") {
      n_rows <- 2
    } else {
      n_rows <- 1
    }
  } else {  # when data is ungrouped
    if (input$character_sentiment_tbl_select_lexicon == "bing") {
      n_rows <- 9
      page_size_values <- seq(6, 18, 3)
    } else {
      n_rows <- 11
      page_size_values <- c(11, 22, 33)
    } 
  }
  
  gt |> make_gt_interactive(
    page_size_default = n_rows, page_sizes = page_size_values
  )
  
}

draw_negation_words_plot <- function(data) {
  
  df <- data
    
  df |> 
    ggplot(aes(
      x = sentiment,
      y = reorder_within(word2, sentiment, word1, sum),
      fill = sentiment > 0
    )) +
    geom_col(show.legend = FALSE) +
    scale_y_reordered() +
    facet_wrap(~ word1, scales = "free_y") +
    scale_fill_viridis_d(end = 0.6, direction = -1) +
    labs(x = "Sentiment", y = "Succeeding Word") +
    gg_theme +
    gg_facet_strips()
  
}

write_negation_words_tbl <- function(input, data) {
  
  if (input$negation_words_tbl_grouped) {
    n_rows <- 1
    page_size_values <- seq(1, length(input$select_negation_words), 1)
  } else {
    data <- data |> ungroup()
    n_rows <- 10
    page_size_values <- seq(5, 25, 5)
  }
  
  data |> 
    gt() |> 
    make_gt_interactive(
      page_size_default = n_rows, page_sizes = page_size_values
    )
  
}
