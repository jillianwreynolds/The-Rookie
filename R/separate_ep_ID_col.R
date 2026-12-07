separate_ep_ID_col <- function(data, rm_cols = FALSE) {
  
  data |> 
    separate_wider_delim(
      ep_ID, "x", names = c("season", "episode"), cols_remove = rm_cols
    ) |> 
    mutate(across(c(season, episode), as.integer))
  
}
