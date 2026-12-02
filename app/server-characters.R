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
    opt_interactive(
      use_sorting = TRUE,
      use_search = TRUE,
      use_page_size_select = TRUE,
      page_size_values = c(seq(10, 40, 10), 54)
    )
  
}
