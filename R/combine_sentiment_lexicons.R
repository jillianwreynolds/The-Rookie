combine_sentiment_lexicons <- function() {
  
  afinn <- get_sentiments("afinn") |> 
    rename(sentiment_afinn = value) |> 
    mutate(lexicon = "afinn")
  
  bing <- get_sentiments("bing") |> 
    rename(sentiment_bing = sentiment) |>  
    mutate(lexicon = "bing")
  
  nrc  <- get_sentiments("nrc") |> 
    rename(sentiment_nrc = sentiment) |> 
    mutate(lexicon = "nrc")
  
  bind_rows(afinn, bing, nrc) |> 
    relocate(lexicon, .after = last_col())
  
}
