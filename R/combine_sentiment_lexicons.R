combine_sentiment_lexicons <- function() {
  
  afinn <- get_sentiments("afinn") |> 
    mutate(sentiment = value |> as.character(), lexicon = "afinn") |> 
    rename(sentiment_afinn = value) |> 
    relocate(sentiment, .after = word)
  
  bing <- get_sentiments("bing") |> mutate(lexicon = "bing")
  
  nrc  <- get_sentiments("nrc") |> mutate(lexicon = "nrc")
  
  bind_rows(afinn, bing, nrc)
  
}
