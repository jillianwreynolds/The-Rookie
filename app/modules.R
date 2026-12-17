selectInput_top6_characters_UI <- function(id) {
  ns <- NS(id)
  uiOutput(ns("filter"))
}

selectInput_top6_characters_server <- function(
    id,
    top6,
    selected_choices = NULL,
    multiple = TRUE
) {
  moduleServer(id, function(input, output, session) {
    
    output$filter <- renderUI({
      
      choices <- top6()$last_name |> str_to_title() |> sort()
      
      if (is.null(selected_choices)) {
        selections <- NULL
      } else if (selected_choices == "all") {
        selections <- choices
      } else {
        selections <- selected_choices
      }
      
      selectInput(
        id,
        "Filter by Character",
        choices  = choices,
        selected = selections,
        multiple = multiple
      )
      
    })
    
  })
}

selectInput_sentiment_UI <- function(id) {
  ns <- NS(id)
  uiOutput(ns("filter"))
}

selectInput_sentiment_server <- function(
    id,
    lexicon,
    selected_choices = NULL,
    afinn, bing, nrc,
    multiple = TRUE
) {
  moduleServer(id, function(input, output, session) {
    
    output$filter <- renderUI({
    
      req(lexicon())
      
      data <- switch(
        lexicon(),
        "afinn" = afinn() |> select(-sentiment_afinn),
        "bing"  = bing(),
        "nrc"   = nrc()
      )
      
      sentiments <- data |> 
        distinct(sentiment) |> 
        pull(sentiment)
      
      choices <- c(sentiments, "NA")
      
      if (is.null(selected_choices)) {
        selections <- NULL
      } else if (selected_choices == "all") {
        selections <- choices
      } else {
        selections <- selected_choices
      }
        
      selectInput(
        id,
        "Filter by Sentiment",
        choices  = choices,
        selected = selections,
        multiple = multiple
      )
      
    })
    
  })
}
