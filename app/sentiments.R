write_sentiment_lexicons_tbl <- function(input, output, afinn, bing, nrc) {
  
  afinn <- afinn() |> mutate(sentiment = sentiment |> as.character())
  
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
    make_gt_interactive(page_size_default = n_rows)
  
}
