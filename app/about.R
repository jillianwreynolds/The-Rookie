
# Project -----------------------------------------------------------------

about_project_cards <- list(
  project = card(
    card_header("About This Project"),
    p(
      "This project uses HTML downloads of episode transcripts from ", tags$a(href="https://the-rookie.fandom.com/", "the-rookie.fandom.com", .noWS = "after", target = "_blank"), ". It uses various ", code("R"), " packages and functions to parse the HTML, extract information, and clean and analyze the data. The tables on this site, such as the Episode Directory, were not a product of manual typing and counting or copying and pasting information from existing lists."
    )
  ),
  status = card(
    card_header("Project Status"),
    "This project is still in progress."
  ),
  objectives = card(
    card_header("Objectives"),
    markdown("
    Explore *The Rookie* with data
    - Exploratory data analysis
    - Text analysis
    - ...
    
    Practice/learn skills
      - Strings and regular expressions
      - Working with large data sets
      - Web development
        - `Shiny`
        - `Shinylive`
        - HTML
        - CSS
        - Bootstrap 5
    ")
  )
)

about_project_panel <- accordion_panel(
  title = "Project",
  layout_column_wrap(
    about_project_cards$project,
    about_project_cards$status,
    about_project_cards$objectives
  )
)

# Data --------------------------------------------------------------------

about_data_cards <- list(
  transcripts = card(
    card_header("Transcripts"),
    p(
      "Episode transcripts were downloaded as page source (HTML) from ", tags$a(href="https://the-rookie.fandom.com/", "the-rookie.fandom.com", .noWS = "after", target = "_blank"), " on August 6, 2026."
    )
  ),
  characters = card(
    card_header("Characters"),
    p("Lists of characters (main, recurring, guest) were scraped from", em("The Rookie", .noWS = "after"), "'s main", tags$a(href="https://en.wikipedia.org/wiki/The_Rookie", "Wikipedia", target = "_blank"), "page between September 10 and 14, 2026.", .noWS = "after")
  ),
  ratings = card(
    card_header("Episode Ratings"),
    p("Episode rating data comes from",  tags$a(href="https://datasets.imdbws.com", "IMDb", target = "_blank"), "data downloaded on July 31, 2026.", .noWS = "after")
  ),
  ep_info = card(
    card_header("Directors, Writers, and US Viewers"),
    p(
      "Directors, writers, and numbers of US viewers (counted in millions) were scraped from", em("The Rookie", .noWS = "after"),"'s list of episodes", tags$a(href="https://en.wikipedia.org/wiki/List_of_The_Rookie_episodes", "Wikipedia", target = "_blank"), "page on November 28, 2026.", .noWS = "after"
    )
  )
)

about_data_panel <- accordion_panel(
  title = "Data",
  layout_column_wrap(
    about_data_cards$transcripts,
    about_data_cards$characters,
    about_data_cards$ep_info,
    about_data_cards$ratings
  )
)


# Methodology -------------------------------------------------------------

packages_tooltip <- tooltip(
  bsicons::bs_icon("info-circle"),
  "This list is not exhaustive; see GitHub repository for a full list of packages used in this project.",
  placement = "right"
)

about_methodology_cards <- list(
  R = card(
    card_header("R"),
    markdown("I use `R`, `RStudio`, and `Quarto` to plan the project and explore and analyze the data. I use the former two for analyzing the data and publishing the results. I use `renv` for package version control. The project combines R, markdown, HTML, CSS, and Bootstrap 5.")
  ),
  github = card(
    card_header("GitHub"),
    "I use GitHub for version tracking and GitHub Pages to publish this website.",
    tags$a(href="https://github.com/jillianwreynolds/The-Rookie/", "GitHub repository", .noWS = "after", target = "_blank")
  ),
  website = card(
    card_header(
      "R packages used for website",
      class = "bg-secondary",
      packages_tooltip
    ),
    markdown("
      - Shiny
      - Shinylive
      - bslib
      - shinyjs
      - nanoparquet
      - insight
      - gt
      - reactable
      - Plotly
    ")
  ),
  analysis = card(
    card_header(
      "R packages used for analysis",
      class = "bg-secondary",
      packages_tooltip
    ),
    markdown("
      - tidyverse, primarily:
        - tidyr
        - dplyr
        - purrr
        - glue
        - ggplot2
      - targets
      - arrow
      - tidytext
      - patchwork
    ")
  ),
  notes = card(
    card_header("Notes"),
    markdown('
      - Dialogue that was recorded and replayed in an episode may be counted more than once. This includes lines from clips shown after "Previously on *The Rookie*..."
      - Most descriptions within a transcript were transcribed such that I was able to use punctuation or HTML code to mark descriptsions as description. Some descriptions were indistinguishable from dialogue, however. I manually coded many descriptions as description rather than dialogue, but it is possible I have not found all instances.
      - Transcripts provide only an approximation of writers\' word choice because scripts may include uses of words that were not included in the aired episode.
     ')
  ),
  stats = card(
    card_header("Statistics"),
    str_c(
      "n = count",
      "Min = minimum",
      "Q1 = first quartile",
      "Q3 = third quartile",
      "Max = maximum",
      "Mean = average",
      "SD = standard deviation",
      sep = "<br>"
    ) |> HTML()
  )
)

about_methodology_panel <- accordion_panel(
  title = "Methodology",
  layout_column_wrap(
    about_methodology_cards$R,
    about_methodology_cards$github,
    about_methodology_cards$website,
    about_methodology_cards$analysis
  ),
  layout_column_wrap(
    about_methodology_cards$notes
  )
)

about_panel <- nav_panel(
  "About",
  accordion(
    about_project_panel,
    about_data_panel,
    about_methodology_panel
  )
)
