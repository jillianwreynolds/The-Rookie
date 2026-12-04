median_season_ratings_UI <- function(id) {
  value_box(
    id = id,
    title = "seasons with a median rating of 7.5 or higher",
    value = textOutput(NS(id, "seasons")),
    showcase = bsicons::bs_icon("star"),
    class = "value-first vb-teal2"
  )
  
}

median_season_ratings_server <- function(id, ratings_stats) {
  moduleServer(id, function(input, output, session) {
    output$seasons <- renderText(
      ratings_stats() |> 
        filter(median >= 7.5) |> 
        nrow()
    )
  })
  
}

rookie_boot_UI <- function(id, term = c("boot", "rookie")) {
  
  ns <- NS(id)
  term <- match.arg(term)
  
  if (term == "boot") {
    text <- 'uses of "boot"'
    bg   <- "#44015450"
  } else if (term == "rookie") {
    text <- 'uses of "rookie"'
    bg   <- "#22A88450"
  }
  
  value_box(
    id = id,
    text,
    textOutput(ns("n_uses")),
    theme = value_box_theme(bg = bg),
    class = "value-first"
  )
  
}

rookie_boot_server <- function(
    id, term = c("boot", "rookie"), rookie_boot_data
) {
  
  term <- match.arg(term)
  moduleServer(id, function(input, output, session) {
    
    output$n_uses <- renderText(
      rookie_boot_data() |> 
        filter(word == term) |> 
        summarise(sum = sum(n)) |> 
        pull(sum)
    )
    
  })
  
}

n_words_UI <- function(id) {
  ns <- NS(id)
  value_box(
    "words (approximately) in the series",
    textOutput(ns("n_words")),
    theme = value_box_theme(bg = medium_orange2, fg = dark_teal),
    class = "value-first"
  )
}

n_words_server <- function(id, n_words) {
  moduleServer(id, function(input, output, session) {
    
    output$n_words <- renderText(
      n_words() |> 
        ungroup() |> 
        summarise(sum = sum(n)) |> 
        pull(sum) |> 
        fmt_value(0)
    )
    
  })
}
