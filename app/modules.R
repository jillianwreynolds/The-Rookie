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
          label = "Filter by Character",
          choices = choices,
          selected = selections,
          multiple = multiple
        )
        
      })
    
  })
}
