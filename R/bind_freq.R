bind_freq1 <- function(data) {
  
  data |> 
    filter(type == "dialogue") |> 
    count(ep_ID, word) |> 
    bind_tf_idf(word, ep_ID, n) |> 
    separate_ep_ID_col()
  
}
