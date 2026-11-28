clean_episodes_table <- function(data) {
  
  data |> 
    mutate(
      title = title |> str_remove("^\"") |> str_remove("\"$"),
      director = director |> 
        str_remove("-\n") |> 
        replace_when(
          str_detect(director, "Yoon Chung") ~ "C. Chi-Yoon Chung",
          director == "S. J. Main Muñoz" ~ "SJ Main Muñoz",
          director == "T.K. Shom" ~ "TK Shom"
        ),
      writer = writer |> str_remove_all(" (?=:)"),
      teleplay = if_else(
        prod_code == 313,
        writer |> str_extract("(?<=Teleplay by: ).+(?=\n)"),
        writer
      ),
      story = if_else(
        prod_code == 313,
        writer |> str_extract("(?<=Story by: ).+"),
        writer
      ),
      release_date = release_date |> 
        str_extract("(?<=\\().+(?=\\))") |> 
        ymd(),
      season = prod_code |> str_extract("^."),
      US_viewers = US_viewers |> 
        str_remove("\\[.+$") %>% 
        replace_when(str_detect(., "N/A") ~ NA_character_) |> 
        as.double()
    ) |> 
    select(-writer) |> 
    relocate(season, .after = ep_number) |> 
    relocate(c(teleplay, story), .after = director) |> 
    mutate(across(1:3, as.integer))
  
}
