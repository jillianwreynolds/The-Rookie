n_episodes_UI <- function(id, n_seasons, bg = yellow2) {
  ns <- NS(id)
  n_seasons <- n_seasons
  value_box(
    glue("episodes across {n_seasons} seasons"),
    textOutput(ns("n_episodes")),
    showcase = bsicons::bs_icon("camera-reels"),
    theme = value_box_theme(bg = bg),
    class = "value-first"
  )
}

n_episodes_server <- function(id, data) {
  moduleServer(id, function(input, output, session) {
    
    output$n_episodes <- renderText(data |> nrow())
    
  })
}

n_words_UI <- function(id, bg = medium_orange2) {
  ns <- NS(id)
  value_box(
    value = textOutput(ns("n_words")),
    "words in the series",
    theme = value_box_theme(bg = bg),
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

rookie_boot_UI <- function(id, term = c("rookie", "boot")) {
  
  ns <- NS(id)
  term <- match.arg(term)
  
  if (term == "rookie") {
    text <- 'uses of "rookie"'
    bg   <- "#44015450"
  } else if (term == "boot") {
    text <- 'uses of "boot"'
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
    id, term = c("rookie", "boot"), rookie_boot_data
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

top6_total_words_UI <- function(id, bg = c("dark_teal", "teal")) {
  ns <- NS(id)
  bg <- match.arg(bg)
  if (bg == "dark_teal") {
    bg_color <- "vb-dark_teal"
  } else if (bg == "teal") {
    bg_color <- "vb-teal"
  }
  value_box(
    "words spoken by the top 6 speakers of the series",
    textOutput(ns("n_words")),
    showcase = bsicons::bs_icon("chat-quote"),
    class = glue("value-first {bg_color}")
  )
}

top6_total_words_server <- function(id, top6_data) {
  moduleServer(id, function(input, output, session) {
    output$n_words <- renderText(
      top6_data() |> nrow() |> fmt_value(0)
    )
  })
}

median_season_ratings_UI <- function(id, bg = teal2) {
  value_box(
    id = id,
    title = "seasons with a median rating of 7.5 or higher",
    value = textOutput(NS(id, "seasons")),
    showcase = bsicons::bs_icon("star"),
    theme = value_box_theme(bg = bg),
    class = "value-first"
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

