library(shiny)
library(shinyjs)
library(nanoparquet)
library(tidyverse)
library(glue)
library(rlang)
library(gt)
library(bslib)
library(patchwork)
library(plotly)
library(insight)
library(shinyFeedback)
library(tidytext)

list(
  "colors.R",
  "themes.R",
  "styles.R",
  "functions.R",
  "modules.R",
  "top6_card.R",
  "episodes.R",
  "words.R",
  "viewers_stats.R",
  "viewers_ratings.R",
  "rookie_boot.R",
  "tf_idf.R",
  "value-box-modules.R",
  "about.R",
  "server-characters.R",
  "draw_chars_gender_plot.R",
  "top6_stats.R",
  "sentiments.R",
  "ratings.R",
  "ratings_stats.R",
  "draw_best_worst_eps_speakers_plot.R",
  "words_rating.R"
) |> 
  walk(\(x) source(x))

# Number of seasons
n_seasons <- 8


apco <- tibble(lower = c(
  "adam",  "boy",    "charles", "david", "edward",
  "frank", "george", "henry",   "ida",   "john",
  "king",  "lincoln", "mary",   "nora",  "ocean",
  "paul",  "queen",   "robert", "sam",   "tom",
  "union", "victor",  "william", "x-ray", "young",
  "zebra"
)) |> 
  mutate(upper = lower |> str_to_title(), .before = 1)

apco_upper_pattern <- apco$upper |> str_flatten("|") %>% str_c("(", ., ")")
apco_lower_pattern <- apco$lower |> str_flatten("|") %>% str_c("(", ., ")")

sentiment_lexicons <- c("afinn", "bing", "nrc")

negating_words <- c("no", "not", "never", "without")
negation_pattern <- str_flatten(negating_words, "|")

# UI nav_panels -----------------------------------------------------------

## home panel --------------------------------------------------------------

### cards ------------------------------------------------------------------

#### pages accordion ------------------------------------------------------

website_pages_accordion <- accordion(
  open     = FALSE,
  multiple = FALSE,
  accordion_panel(
    "Home",
    inline_markdown("
      - Series overview information
      - Episodes
    ")
  ),
  accordion_panel(
    "About",
    inline_markdown("
      - Project
      - Data
      - Methodology
    ")
  ),
  accordion_panel(
    "Transcripts",
    inline_markdown("
      Transcripts and variations in transcription
      
      - Scene headings
    ")
  ),
  accordion_panel(
    "Words",
    inline_markdown('
      - Words
      - Usage of "rookie" and "boot
      - Police titles
      - Call signs
      - Words in episode titles
      - Term frequency-inverse document frequency (TF-IDF)
    ')
  ),
  accordion_panel(
    "Characters",
    inline_markdown("
      - Words and characters
      - Characters
    ")
  ),
  accordion_panel(
    "Sentiments",
    inline_markdown("
      - Sentiment by character
      - Sentiment and negation
      - Sentiment lexicons
    ")
  ),
  accordion_panel(
    "Episode Ratings",
    inline_markdown("
      - Episode ratings
      - Words and ratings
      - Viewers and ratings
      - Words, viewers, and ratings
    ")
  )
)

#### card list ------------------------------------------------------------

cards_home <- list(
  pages = card(
    card_header("Website Pages"),
    website_pages_accordion,
    class = "card-dark"
  ),
  directory = card(
    card_header(
      "Episode Directory",
      class = "bg-secondary",
      tooltip(
        bsicons::bs_icon("info-circle"),
        "To filter episodes by season, click the gear icon to the right.",
        placement = "right"
      ),
      popover(
        bsicons::bs_icon("gear", title = "Settings", class = "ms-auto"),
        title = "Filter by Season",
        selectInput(
          "filter_season",
          label = NULL,
          choices = 1:n_seasons,
          multiple = TRUE
        ),
        actionButton(
          "reset_season_filter", "Reset Filter", class = "btn-reset"
        ),
        placement = "right"
      )
    ),
    gt_output("episodes"),
    min_height = "600px"
  ),
  series_stats = card(
    card_header("Series Statistics", tooltip(
      bsicons::bs_icon("info-circle"),
      "Click column headings to sort values in ascending or descending order.",
      placement = "right"
    )),
    gt_output("series_stats")
  ),
  US_viewers = viewers_stats_UI("viewers_stats_home"),
  prod_code = card(
    card_header("Production Code Mismatches"),
    htmlOutput("prod_code_diff"),
    tags$details(
      tags$summary("Click here to see a table of all mismatches"),
      gt_output("prod_code")
    ),
    full_screen = TRUE
  ),
  story_teleplay = card(
    card_header("Story and Teleplay"),
    htmlOutput("story_teleplay_text", inline = TRUE),
    gt_output("story_teleplay_tbl")
  )
)


### value boxes -----------------------------------------------------------

home_vbs <- list(
  n_episodes = n_episodes_UI("n_episodes_home", n_seasons),
  ratings = median_season_ratings_UI("msr_home"),
  n_boot = rookie_boot_UI("n_boot_home", "boot"),
  n_rookie = rookie_boot_UI("n_rookie_home", "rookie"),
  n_words = n_words_UI("n_words_home"),
  n_writers = value_box(
    "writers and writing teams",
    textOutput("n_writers"),
    theme = value_box_theme(bg = light_green),
    class = "value-first"
  )
)

### nav_panel -------------------------------------------------------------

row1_layouts <- {list(
  "stats_6" = layout_column_wrap(
    fillable = FALSE,
    cards_home$series_stats,
    layout_column_wrap(
      width = 1/3,
      home_vbs$n_episodes,
      home_vbs$ratings,
      top6_UI("top6_home"),
      home_vbs$n_rookie,
      home_vbs$n_boot,
      home_vbs$n_words
    ),
    style = css(grid_template_columns = "2fr 3fr")
  ),
  "6_stats" = layout_column_wrap(
    fillable = FALSE,
    layout_column_wrap(
      width = 1/3,
      home_vbs$n_episodes,
      home_vbs$ratings,
      top6_UI("top6_home"),
      home_vbs$n_boot,
      home_vbs$n_rookie,
      home_vbs$n_words
    ),
    cards_home$series_stats,
    style = css(grid_template_columns = "3fr 2fr")
  ),
  "2_stats_4" = layout_column_wrap(
    layout_column_wrap(
      width = 1,
      home_vbs$n_episodes,
      home_vbs$ratings
    ),
    cards_home$series_stats,
    layout_column_wrap(
      home_vbs$n_words,
      top6_UI("top6_home"),
      home_vbs$n_boot,
      home_vbs$n_rookie
    ),
    style = css(grid_template_columns = "1fr 2fr 2fr")
  ),
  "4_stats_2" = layout_column_wrap(
    layout_column_wrap(
      home_vbs$n_words,
      top6_UI("top6_home"),
      home_vbs$n_boot,
      home_vbs$n_rookie
    ),
    cards_home$series_stats,
    layout_column_wrap(
      width = 1,
      home_vbs$n_episodes,
      home_vbs$ratings
    ),
    style = css(grid_template_columns = "2fr 2fr 1fr")
  )
)}

home_panel <- nav_panel(
  useShinyjs(), # triggers warning about expected contents of nav containers
  useShinyFeedback(), # also triggers warning
  title = "Home",
  p("By Jillian W. Reynolds", style = "font-size:22px"),
  row1_layouts[[1]],
  layout_column_wrap(
    width = 1/2,
    fillable = FALSE,
    cards_home$US_viewers,
    cards_home$pages
  ),
  layout_column_wrap(
    width = 1/2,
    fillable = FALSE,
    layout_column_wrap(
      width = 1,
      fillable = FALSE,
      cards_home$prod_code,
      cards_home$story_teleplay
    ),
    cards_home$directory
  )
)

## transcripts panel ------------------------------------------------------

### cards -----------------------------------------------------------------

cards_transcripts <- list(
  scene_headings = card(
    card_header("Scene Headings"),
    layout_column_wrap(
      card(
        plotOutput("scene_headings_plot"),
        full_screen = TRUE,
        class = "borderless-card"
      ),
      card(
        "There is vast variation in whether and how scene headings were used in episode transcripts. Analysis of scene types would be interesting, but it would need to establish which episode transcripts use scene headings systematically and which episode transcripts use scene headings but do so unsystematically.",
        gt_output("scene_headings_tbl"),
        class = "borderless-card"
      ),
      style = css(grid_template_columns = "4fr 1fr")
    )
  )
)


### value boxes -----------------------------------------------------------

transcripts_vbs <- list(
  n_episodes = n_episodes_UI("n_episodes_transcripts", n_seasons, light_green2)
)

### nav_panel -------------------------------------------------------------

transcripts_panel <- nav_panel(
  title = "Transcripts",
  layout_column_wrap(
    width = 1/4,
    transcripts_vbs$n_episodes
  ),
  layout_column_wrap(
    cards_transcripts$scene_headings
  )
)

## words panel ------------------------------------------------------------

### cards -----------------------------------------------------------------

rookie_boot_tooltip_text <- '"Rookie" and "boot" include plural, possessive, and plural possessive forms.'

cards_words <- list(
  episode_titles = card(
    card_header(
      "Word Frequencies in Episode Titles",
      class = "bg-secondary",
      tooltip(
        id = "tooltip",
        bsicons::bs_icon("info-circle"),
        inline_markdown('This table uses `tidytext::stop_words` to exclude words in the "snowball" lexicon.'),
        placement = "top"
      ),
      toolbar("Episode titles:", toolbar_input_select(
        "show_episode_titles",
        label = "Show episode titles?",
        choices = c("Show" = 1, "Hide" = 2),
        tooltip = FALSE
      ))
    ),
    gt_output("episode_titles_tbl")
  ),
  rookie_boot = navset_card_pill(
    full_screen = TRUE,
    title = span(
      'Usage of the Terms "Rookie" and "Boot"',
      tooltip(
        bsicons::bs_icon("info-circle"),
        glue('{rookie_boot_tooltip_text} One instance of "#RookieHeroes" is not shown on the plot or in the table.')
      )
    ),
    nav_spacer(),
    nav_panel(
      "Plot",
      toolbar("Statistic:", toolbar_input_select(
        "rookie_boot_plot_stat",
        label = "Statistic",
        choices = c("Count" = "n", "Average" = "mean"),
        selected = "mean",
        tooltip = FALSE
      )),
      plotOutput("rookie_boot_plot")
    ),
    nav_panel(
      "Table",
      toolbar("Filter Rows:", toolbar_input_select(
        "rookie_boot_tbl_filter",
        label = "Filter Rows",
        choices = c("All", '"Boot"' = "boot", '"Rookie"' = "rookie"),
        selected = "All",
        tooltip = FALSE
      )),
      gt_output("rookie_boot_tbl")
    )
  ),
  rookie_boot_writers = navset_card_pill(
    title = span(
      'Usage of the Terms "Rookie" and "Boot" by Writer',
      tooltip(
        bsicons::bs_icon("info-circle"),
        rookie_boot_tooltip_text
      )
    ),
    nav_spacer(),
    nav_panel(
      "Comparison",
      'The proportion of writers who use "boot" more than "rookie" varies from season to season.',
      navset_card_pill(
        title = "Comparing Writers Across Seasons",
        full_screen = TRUE,
        nav_spacer(),
        nav_panel("Plot", plotOutput("rookie_boot_writer_comp_plot")),
        nav_panel(
          span("Table", tooltip(bsicons::bs_icon("info-circle"), "This table reports numbers, not proportions, of writers.")),
          gt_output("rookie_boot_writer_comp_tbl")
        )
      ) |> 
        tagAppendAttributes(class = "navset_navset_card")
    ),
    nav_panel(
      "Table",
      layout_column_wrap(
        # width = 1/2,
        selectInput(
          "rookie_boot_writers_filter_season",
          "Filter by Season",
          choices = 1:8,
          multiple = TRUE
        ),
        checkboxGroupInput(
          "rookie_boot_writers_filter_term",
          "Filter by Term",
          choices = c('"Boot"' = 1, '"Rookie"' = 2),
        ),
        uiOutput("rookie_boot_writers_filter_writer")
      ),
      gt_output("rookie_boot_writers_tbl")
    )
  ),
  lyrics = navset_card_pill(
    title = "Lyrics",
    nav_spacer(),
    nav_panel("Plot", plotOutput("lyrics_plot")) |> 
      tagAppendAttributes(class = "legend-toggle-off"),
    nav_panel("Table", gt_output("lyrics_tbl"))
  ),
  tf_idf = card(
    card_header("Term Frequency-Inverse Document Frequency (TF-IDF)"),
    layout_sidebar(
      sidebar = sidebar(
        radioButtons(
          "tf_idf_plot_opt",
          label = "Plot Options",
          choices = c(
            "Highest and Lowest Rated Episodes" = "default",
            "Select Episodes"                   = "select",
            "Show Random Episodes"              = "random"
          )
        ),
        conditionalPanel(
          "input.tf_idf_plot_opt == 'select'",
          selectInput(
            "tf_idf_select_eps",
            "Which episodes?",
            choices = NULL,
            multiple = TRUE
          )
        ),
        conditionalPanel(
          "input.tf_idf_plot_opt == 'random'",
          sliderInput(
            "tf_idf_n_eps", "How many episodes?", value = 3, min = 1, max = 4
          ),
          actionButton("tf_idf_plot_new_sample", "New Episodes", class = "btn-reset")
        ),
        bg = teal2,
        fg = dark_teal
      ),
      plotOutput("tf_idf_plot")
    ),
    full_screen = TRUE
  ),
  police_titles = navset_card_pill(
    title = span("Police Titles", tooltip(
      bsicons::bs_icon("info-circle"),
    HTML('Titles include plural, possessive, and plural possessive forms. "P1" does not include usages of "rookie" or "boot."<br><br>The plot and table here are based only on occurences of terms (i.e., without context), so some uses of titles may not refer to a police rank or to a character with a certain rank. For example, Jackson asks, "You mean Captain Suspicious?" in episode 2x12.')
    )),
    nav_spacer(),
    nav_panel("Plot", plotlyOutput("police_titles_plot", height = "500px")) |> 
      tagAppendAttributes(class = "legend-toggle-off"),
    nav_panel("Table", gt_output("police_titles_tbl")),
    full_screen = TRUE
  ),
  call_signs = navset_card_pill(
    title = span("Call Signs", tooltip(
      bsicons::bs_icon("info-circle"),
      HTML('The plots for "Adam" and "Lincoln" call signs show only the call signs used at least thrice in the series; call signs used only once are included in the table.<br><br>For the plots and table, call signs that use "L" (e.g., 7-L-20) or "Air" have been counted as call signs using "Lincoln" or "Airship," respectively.')
    )),
    nav_spacer(),
    nav_panel(
      "Plot",
      toolbar("Unit Types:", toolbar_input_select(
        "call_signs_plot_unit_type",
        label = "Unit Types",
        choices = c('"Adam" and "Lincoln"' = 1, "Other" = 2),
        tooltip = FALSE
      )),
      plotlyOutput("call_signs_plot", height = "550px")
    ) |> 
      tagAppendAttributes(class = "legend-toggle-off"),
    nav_panel(
      "Table",
      # textOutput("call_signs_incomplete"),
      gt_output("call_signs_tbl")
    ),
    nav_panel(
      'Word vs. Letter for Unit Type',
      htmlOutput("call_signs_word_letter_text"),
      gt_output("call_signs_word_letter_tbl")
    )
  )
)


### value boxes -----------------------------------------------------------

words_vbs <- list(
  n_boot   = rookie_boot_UI("n_boot_words",   "boot"),
  n_rookie = rookie_boot_UI("n_rookie_words", "rookie"),
  n_words  = n_words_UI("n_words_words", yellow2)
)


### nav_panel -------------------------------------------------------------

words_panel <- nav_panel(
  title = "Words",
  layout_column_wrap(
    width = 1/2,
    fillable = FALSE,
    layout_column_wrap(
      width = 1/2,
      words_vbs$n_rookie,
      words_vbs$n_words,
      words_vbs$n_boot
    ),
    cards_words$rookie_boot
  ),
  layout_column_wrap(
    width = 1/2,
    cards_words$lyrics,
    cards_words$rookie_boot_writers
  ),
  layout_column_wrap(
    width = 1/2,
    cards_words$police_titles,
    cards_words$call_signs
  ),
  layout_column_wrap(
    width = 1/2,
    cards_words$episode_titles,
    cards_words$tf_idf
  )
)

## characters panel --------------------------------------------------------

### cards ------------------------------------------------------------------

char_types <- c("Main" = "main", "Recurring" = "recurring")

cards_characters <- list(
  words_by_character = card(
    card_header(
      "Number of Words by Character",
      class = "bg-secondary",
      tooltip(
        bsicons::bs_icon("info-circle"),
        HTML("This table lists characters from <i>The Rookie</i>'s Wikipedia page, specifically those in the lists of main or recurring characters. Analysis will focus on a subset of these characters."),
        placement = "right"
      )
    ),
    layout_column_wrap(
      uiOutput("char_selection"),
      checkboxGroupInput(
        "char_type_filter",
        "Filter by Character Type",
        choices = char_types,
        selected = char_types
      )
    ),
    gt_output("words_by_chars")
  ),
  words_top6 = navset_card_pill(
    full_screen = FALSE,
    title = span(
      "Words per Season for the Top 6 Speakers",
      class = "bg-secondary",
      tooltip(
        bsicons::bs_icon("info-circle"),
        '"Count" refers to the total number of words spoken by each character in each season. "Proportion" refers the proportion, as a percent, of words spoken by each character in each season (character\'s number of words in a season divided by total words in the season).',
        placement = "right"
      )
    ),
    nav_spacer(),
    nav_panel(
      "Plot",
      toolbar("Statistic:", toolbar_input_select(
        "word_stat",
        "Statistic",
        choices = c("Count" = "n", "Proportion" = "prop"),
        selected = "prop",
        tooltip = FALSE
      )),
      plotlyOutput("top6_plot")
    ),
    nav_panel(
      title = span("Table", tooltip(
        bsicons::bs_icon("info-circle"),
        "Click season numbers to expand and collapse rows.",
        placement = "top"
      )),
      uiOutput("top6_tbl")
    )
  ),
  gender_plot = card(
    full_screen = TRUE,
    card_header("Character Genders by Character Type"),
    plotOutput("chars_gender_plot")
  ),
  top6_stats = card(
    card_header(
      "Summary Statistics for the Top 6 Speakers"
    ),
    uiOutput("filter_top6_stats_UI"),
    gt_output("top6_stats")
  )
)


### value boxes -----------------------------------------------------------

characters_vbs <- list(
  top6_total_words = top6_total_words_UI("top6_tw_chars")
)

### nav_panel -------------------------------------------------------------

characters_panel <- nav_panel(
  title = "Characters",
  layout_column_wrap(
    layout_column_wrap(
      top6_UI("top6_chars_panel"),
      characters_vbs$top6_total_words
    ),
    cards_characters$words_top6,
    cards_characters$gender_plot,
    style = css(grid_template_columns = "3fr 7fr 7fr")
  ),
  layout_column_wrap(
    width = 1/2,
    # cards_characters$table,
    cards_characters$words_by_character,
    cards_characters$top6_stats,
    heights_equal = "row",
    style = css(grid_template_columns = "5fr 7fr")
  )
)

## sentiments panel -------------------------------------------------------

### cards -----------------------------------------------------------------

sentiments_cards <- list(
  lexicons = card(
    card_header("Sentiment Lexicons"),
    checkboxGroupInput(
      "sentiment_lexicons_tbl_select",
      label = "Lexicons",
      choices = sentiment_lexicons,
      selected = sentiment_lexicons
    ),
    gt_output("sentiment_lexicons_tbl")
  ),
  characters = card(
    card_header("Sentiment by Character"),
    layout_column_wrap(
      width = 1/2,
      selectInput_top6_characters_UI("character_sentiment_tbl_char_select"),
      checkboxInput(
        "character_sentiment_tbl_group", "Group by character", TRUE
      ),
      radioButtons(
        "character_sentiment_tbl_select_lexicon",
        "Lexicon",
        choices = sentiment_lexicons,
        selected = "bing"
      ),
      selectInput_sentiment_UI("character_sentiment_tbl_filter_sentiment")
    ),
    gt_output("character_sentiment_tbl"),
    fill = FALSE
  ),
  negation_words = card(
    card_header("Sentiment and Negation", tooltip(
      bsicons::bs_icon("info-circle"),
      HTML("These statistics were calculated with only the words that appear in the AFINN sentiment lexicon. The plot and table show the ten bigrams with the greatest absolute value of sentiment.")
    )),
    "sentiment = AFINN value * number of occurences",
    selectInput(
      "select_negation_words",
      "Negating Words",
      choices = negating_words,
      selected = c("no", "not"),
      multiple = TRUE
    ),
    navset_card_pill(
      nav_spacer(),
      nav_panel(
        "Plot",
        plotOutput("negation_words_plot")
      ),
      nav_panel(
        "Table",
        checkboxInput(
          "negation_words_tbl_grouped", "Group by negating word", TRUE
        ),
        gt_output("negation_words_tbl")
      )
    ) |> 
      tagAppendAttributes(class = "navset_navset_card"),
  full_screen = TRUE  
  )
)

### nav_panel -------------------------------------------------------------

sentiments_panel <- nav_panel(
  title = "Sentiments",
  layout_column_wrap(
    width = 1/2,
    sentiments_cards$characters,
    sentiments_cards$negation_words
  ),
  layout_column_wrap(
    width = 1/2,
    sentiments_cards$lexicons
  )
)

## ratings panel -----------------------------------------------------------

### cards ------------------------------------------------------------------

cards_ratings <- list(
  ratings = navset_card_pill(
    title = "Episode Ratings",
    full_screen = TRUE,
    nav_spacer(),
    nav_panel(
      "Plot",
      checkboxInput("full_rating_scale", "View full rating scale?"),
      plotOutput("ratings_plot")
    ),
    nav_panel(
      "Animation",
      checkboxInput("full_rating_scale2", "View full rating scale?"),
      tags$div(class = "rookie-slider", sliderInput(
        "ratings_slider",
        "Season",
        value = 0,
        min = 0,
        max = 8,
        step = 1,
        animate = animationOptions(interval = 1500, loop = TRUE)
      )),
      plotOutput("ratings_animation")
    ),
    nav_panel(
      "Table", gt_output("ratings_tbl")
    )
  ),
  ratings_stats = navset_card_pill(
    full_screen = TRUE,
    title = "Summary Statistics for Episode Ratings",
    nav_spacer(),
    nav_panel("Plot", plotOutput("ratings_stats_plot")),
    nav_panel("Table", gt_output("ratings_stats_tbl"))
  ),
  speakers_prop = card(
    full_screen = TRUE,
    card_header("Proportions of Words in Highest and Lowest Rated Episodes for the Top 6 Speakers of the Series"),
    plotOutput("best_worst_eps_speakers")
  ),
  viewers_ratings = navset_card_pill(
    full_screen = TRUE,
    title = span(
      "Number of US Viewers, Number of Votes, and Episode Ratings",
      class = "bg-secondary"
    ),
    nav_spacer(),
    nav_panel("Plot", plotlyOutput("viewers_ratings_plot")),
    nav_panel(
      title = span("Correlations", tooltip(
        bsicons::bs_icon("info-circle"),
        inline_markdown('`cor.test` with `method = "pearson"`, `alternative = "two-sided"`, and 95% confidence interval'),
        placement = "top"
      )),
      gt_output("viewers_ratings_cor")
    )
  ),
  US_viewers = viewers_stats_UI("viewers_stats_ER")
)

### value boxes -----------------------------------------------------------

ratings_vbs <- list(
  median_season_ratings = median_season_ratings_UI("msr_ratings"),
  highest = value_box(
    "Highest Rating",
    value = textOutput("highest_rating"),
    textOutput("highest_rating_eps"),
    showcase = bsicons::bs_icon("arrow-up"),
    theme = "success-subtle"
  ),
  lowest = value_box(
    "Lowest Rating",
    value = textOutput("lowest_rating"),
    textOutput("lowest_rating_eps"),
    showcase = bsicons::bs_icon("arrow-down"),
    theme = "danger-subtle"
  ),
  average = value_box(
    "Average Rating",
    value = textOutput("average_rating"),
    textOutput("average_rating_eps"),
    theme = value_box_theme(bg = yellow2)
  )
)

### nav_panel -------------------------------------------------------------

ratings_panel <- nav_panel(
  title = "Episode Ratings",
  layout_column_wrap(
    width = 1/2,
    heights_equal = "row",
    layout_column_wrap(
      width = 1/2,
      ratings_vbs$median_season_ratings,
      ratings_vbs$highest,
      ratings_vbs$average,
      ratings_vbs$lowest
    ),
    cards_ratings$ratings
  ),
  layout_column_wrap(
    cards_ratings$speakers_prop,
    cards_ratings$ratings_stats
  ),
  layout_column_wrap(
    width = 1/2,
    cards_ratings$viewers_ratings,
    cards_ratings$US_viewers
  )
)

# UI ----------------------------------------------------------------------

ui <- page_navbar(
  theme = rookie_theme,
  tags$style(type = "text/css", css),
  tags$script(src = "https://cdn.plot.ly/plotly-4.1.1.min.js"),
    # so multiple plotly plots on a panel will render
  fillable = FALSE,
  navbar_options = navbar_options(bg = dark_teal),
  title = h1(
    em("The Rookie"), " Transcript Analysis",
    style = glue("color:{yellow}")
  ),
  nav_spacer(),
  home_panel,
  about_panel,
  transcripts_panel,
  words_panel,
  characters_panel,
  sentiments_panel,
  ratings_panel
)

# Server ------------------------------------------------------------------

server <- function(input, output, session) {
  
  
# read parquet files ------------------------------------------------------
  
  parquet_files <- tribble(
    ~name,                ~file,                          ~weight,
    "episodes",           "transcripts_parquet.parquet",  1,
    "ep_info",            "episodes_table.parquet",       1,
    "characters",         "characters_parquet.parquet",   1,
    "characters_long",    "characters_long.parquet",      1,
    "ratings",            "episode_ratings.parquet",      1,
    "tokens1_raw",        "tokens1_raw.parquet",          5,
    "tokens2_raw",        "tokens2_raw.parquet",          9,
    "tokens3_raw",        "tokens3_raw.parquet",          12,
    "snowball_stopwords", "snowball_stopwords.parquet",   1,
    "sentiments",         "sentiments.parquet",           1,
    "df_raw",             "df_raw.parquet",               5,
    "tokens1_freq",       "tokens1_bind_freq.parquet",    5
  )
  
  pb_max <- sum(parquet_files$weight)
  
  data <- reactive({
    withProgress(
      {
        parquet_files |> 
          pmap(function(name, file, weight) {
            data <- read_parquet(file)
            incProgress(weight / pb_max)
            data
          }) |> 
          set_names(parquet_files$name)
      },
      message = "Loading data...",
      detail = "This may take several seconds...",
      value = 0
    )
  })
  
# derived data ------------------------------------------------------------

  n_episodes <- reactive(
    data()$episodes |> select(season, episode) |> count(season)
  )
  
  n_words <- reactive({
    data()$tokens1_raw |> 
      filter(type == "dialogue") |> 
      group_by(season) |> 
      count()
  })
  
  characters <- reactive({
    data()$characters |> 
      select(ends_with("name"), type) |> 
      mutate(first_name = first_name |> str_replace("NICHOLAS", "NICK")) |> 
      filter(type %in% c("main", "recurring"))
  })
  
  chars_tbl <- reactive({
    characters() |> 
      unite("character", c(first_name, last_name)) |> 
      clean_chars_col()
  })
  
  chars_vec <- reactive(chars_tbl() |> pull(character))
  
  main_chars_vec <- reactive(
    chars_tbl() |> filter(type == "main") |> pull(character)
  )
  recurring_chars_vec <- reactive(
    chars_tbl() |> filter(type == "recurring") |> pull(character)
  )
  
  top6 <- reactive({
    data()$tokens1_raw |> 
      group_by(sp3, sp4) |> 
      filter(type == "dialogue") |> 
      count(sort = TRUE) |> 
      ungroup() |> 
      head(6) |> 
      select(-n) |> 
      rename(first_name = sp3, last_name = sp4)
  })
  
  filter_characters <- function(
    data,
    filter = c("top6", "main", "recurring", "all")
  ) {
    
    filter <- match.arg(filter)
    
    chars <- switch(
      filter,
      top6      = top6(),
      main      = characters()[characters()$type == "main", ],
      recurring = characters()[characters()$type == "recurring", ],
      all       = characters()
    )
    
    data |> filter(when_all(
      sp3 %in% chars$first_name,
      sp4 %in% chars$last_name
    )) |> 
      filter_out(when_all(sp3 == "AARON", sp4 == "MURRAY"))
    
  }
  
  
  top6_data <- reactive({
    data()$tokens1_raw |>
      filter(type == "dialogue") |>
      filter_characters("top6")
  })
  
  top6_count <- reactive({
    data()$tokens1_raw |>
      filter(type == "dialogue") |>
      filter_characters("top6") |> 
      group_by(season, sp4) |>
      count()
  })
  
  top6_prop <- reactive({
    top6_count() |> 
      left_join(n_words() |> rename(season_total = n), join_by(season)) |> 
      mutate(prop = n / season_total)
  })
  
  ratings <- reactive({
    data()$ratings |> 
      left_join(data()$episodes, join_by(season, episode)) |> 
      select(-ep_number) |> 
      relocate(title, .after = episode) |> 
      arrange(season, episode)
  })
  
  ratings_dist <- reactive(
    data()$ratings |> 
      group_by(season) |> 
      count(rating)
  )
  
  ratings_stats <- reactive({
    data()$ratings |> 
      group_by(season) |> 
      summarise(
        min = min(rating),
        q1 = quantile(rating, 0.25),
        median = median(rating),
        q3 = quantile(rating, 0.75),
        max = max(rating),
        mean = mean(rating),
        sd = sd(rating)
      )
    })
  
  top6_word_ratings_data <- reactive({
    counts <- top6_data() |> 
      group_by(sp4, season, episode) |> 
      count() |> 
      ungroup()
    totals <- top6_data() |> 
      group_by(season, episode) |> 
      count() |> 
      ungroup() |> 
      rename(episode_total = n)
    counts |> 
      left_join(totals, join_by(season, episode)) |> 
      mutate(prop = n / episode_total) |> 
      left_join(ratings() |> select(-title), join_by(season, episode))
  })
  
  rookie_boot_data <- reactive({
    data()$tokens1_raw |> 
      select(season, word) |> 
      filter_rookie_boot() |> 
      group_by(season, word) |> 
      count() |> 
      left_join(
        n_episodes() |> rename(number_of_episodes = n), join_by(season)
      ) |> 
      ungroup() |> 
      filter_out(word == "other") |>  # One use of "RookieHeroes" (a hashtag)
      mutate(mean = n / number_of_episodes)
  })
  
  viewers_stats <- reactive({
    data()$episodes |> 
      filter_out(is.na(US_viewers)) |> 
      group_by(season) |> 
      summarise(
        min = min(US_viewers, na.rm = TRUE),
        q1 = quantile(US_viewers, 0.25, na.rm = TRUE),
        median = median(US_viewers, na.rm = TRUE),
        q3 = quantile(US_viewers, 0.75, na.rm = TRUE),
        max = max(US_viewers, na.rm = TRUE),
        mean = mean(US_viewers, na.rm = TRUE),
        SD = sd(US_viewers, na.rm = TRUE)
      )
  })
  
  rookie_boot_writers_data <- reactive({
    
    writers <- data()$ep_info |>
      group_by(season) |>
      count(teleplay) |> 
      rename(n_episodes = n)
    
    data()$tokens1_raw |>
      filter_rookie_boot() |>
      group_by(season, word) |>
      left_join(data()$ep_info, join_by(season, episode)) |> 
      count(teleplay, sort = TRUE) |>
      rename(n_uses = n) |> 
      left_join(writers, join_by(season, teleplay)) |>
      ungroup() |> 
      mutate(mean = n_uses / n_episodes) |> 
      arrange(season, teleplay, word)
    
  })
  
  scene_headings <- reactive(data()$df_raw |> filter(type == "scene_heading"))
  
  lyrics <- reactive(data()$tokens1_raw |> filter(dialogue_type == "lyrics"))
  
  lyrics_data <- reactive(
    lyrics() |> 
      count(season, sp3, sp4) |> 
      create_chars_col(sp3, sp4, rm = TRUE) |> 
      clean_chars_col() |> 
      rename(singer = character)
  )
  
  police_titles <- reactive({
    
    ending_pattern <- "\'?s?\'?$"
    
    police_rank_patterns <- str_c(
      "^p((ii)|(2))", "^p((iii)|(3))", "officer",
      "sarge", "sergeant", "detective", "lieutenant", "captain",
      sep = "|"
    )
    
    one_word_titles <- data()$tokens1_raw |> 
      select(season, episode, type, unnested, word) |> 
      filter(type == "dialogue") |> 
      filter(when_any(
        str_detect(unnested, str_c("^P((I)|(1))", ending_pattern)),
        str_detect(unnested, str_c("^(TO|T\\.O\\.)", ending_pattern)),
        str_detect(word, str_c("^", police_rank_patterns, ending_pattern))
      )) |> 
      mutate(
        word = word |> 
          str_remove("\'?s?\'?$") |> 
          str_replace("^pi$", "p1") |> 
          str_replace("t\\.o\\.", "to")
      ) |> 
      count(season, word) |> 
      mutate(
        word = case_when(
          str_detect(word, "p\\d") ~ str_to_upper(word),
          word == "to" ~ "TO",
          .default = str_to_title(word)
        ),
        word1 = ""
      ) |> 
      rename(word2 = word) |> 
      relocate(word1, .before = word2)
    
    two_word_titles <- data()$tokens2_raw |> 
      select(season, episode, type, unnested:word2) |> 
      filter(type == "dialogue") |> 
      filter(when_any(
        # when_all(word1 == "police", str_detect(word2, "officer\'?s?\'?")),
        # when_all(word1 == "k9", str_detect(word2, "officer\'?s?\'?")),
        # when_all(word1 == "canine", str_detect(word2, "officer\'?s?\'?")),
        when_all(word1 == "watch", str_detect(word2, "commander\'?s?\'?")),
        when_all(word1 == "lieutenant", str_detect(word2, "commander\'?s?\'?")),
        when_all(word1 == "detective", str_detect(word2, "sergeant\'?s?\'?"))
      )) |>
      mutate(word2 = word2 |> str_remove("\'?s?$")) |> 
      count(season, word1, word2) |> 
      mutate(across(starts_with("w"), str_to_title))
    
    bind_rows(one_word_titles, two_word_titles)
    
  })
  
  filter_sentiments <- function(
    data, lexicon = c("afinn", "bing", "nrc"), keep_lexicon = TRUE
  ) {
    lexicon <- arg_match(lexicon)
    data <- data |> filter(lexicon == .env$lexicon)
    
    if (lexicon != "afinn") {
      data <- data |> select(-sentiment_afinn)
    }
    if (!keep_lexicon) {
      data <- data |> select(-lexicon)
    }
    data
  }
  
  afinn <- reactive({
    data()$sentiments |> filter_sentiments("afinn")
  })
  bing <- reactive({
    data()$sentiments |> filter_sentiments("bing")
  })
  nrc <- reactive({
    data()$sentiments |> filter_sentiments("nrc")
  })
  
  
# MODULES -----------------------------------------------------------------
  
  top6_server("top6_home", top6)
  top6_server("top6_chars_panel", top6)
  
  n_episodes_server("n_episodes_home", data()$episodes)
  n_episodes_server("n_episodes_transcripts", data()$episodes)
  
  n_words_server("n_words_home",  n_words)
  n_words_server("n_words_words", n_words)
  
  rookie_boot_server("n_boot_home",    "boot", rookie_boot_data)
  rookie_boot_server("n_rookie_home",  "rookie", rookie_boot_data)
  rookie_boot_server("n_boot_words",   "boot", rookie_boot_data)
  rookie_boot_server("n_rookie_words", "rookie", rookie_boot_data)
  
  top6_total_words_server("top6_tw_chars", top6_data)
  
  median_season_ratings_server("msr_home", ratings_stats)
  median_season_ratings_server("msr_ratings", ratings_stats)
  
  selectInput_top6_characters_server(
    "character_sentiment_tbl_char_select", top6, "all"
  )
  
  selectInput_sentiment_server(
    "character_sentiment_tbl_filter_sentiment",
    lexicon = reactive(input$character_sentiment_tbl_select_lexicon),
    selected_choices = "all",
    afinn, bing, nrc
  )
  
# home --------------------------------------------------------------------
  
  observeEvent(input$reset_season_filter, reset("filter_season"))
  
  output$episodes <- render_gt(
    write_episodes_tbl(input, output, data()$episodes)
  )
  
  output$series_stats <- render_gt(
    write_series_stats_tbl(input, output, n_episodes, n_words)
  )
  
  output$episode_titles_tbl <- render_gt(
    write_episode_titles_tbl(
      input, output, data()$episodes, data()$snowball_stopwords
    )
  )
  
  output$n_writers <- renderText(
    data()$tokens1_raw |> distinct(teleplay) |> nrow()
  )
  
  prod_code_mismatches <- reactive({
    data()$episodes |> 
      select(title, season, episode, prod_code, release_date) |> 
      filter(str_c(season, str_pad(episode, 2, pad = "0")) != prod_code) |> 
      mutate(
        diff = (prod_code |> str_extract(".{2}$") |> as.integer()) - episode,
        .after = prod_code
      )
  })
  
  output$prod_code_diff <- renderText(
    get_prod_code_diff_text(prod_code_mismatches())
  )
  
  output$prod_code <- render_gt(write_prod_codes_tbl(prod_code_mismatches()))
  
  story_teleplay_mismatches <- reactive({
    data()$ep_info |> filter(story != teleplay)
  })
  
  output$story_teleplay_text <- renderText(
    get_story_teleplay_text(story_teleplay_mismatches())
  )
  
  output$story_teleplay_tbl <- render_gt(
    write_story_teleplay_tbl(story_teleplay_mismatches())
  )
  
# transcripts -------------------------------------------------------------
  
  output$scene_headings_plot <- renderPlot({
    scene_headings() |>
      count(ep_number, scene_type) |> 
      mutate(
        ep_number = ep_number |> 
          as.character() |> 
          fct(levels = 1:144 |> as.character()),
        scene_type = scene_type |> 
          replace_when(
            scene_type == "EXT" ~ "Exterior", scene_type == "INT" ~ "Interior"
          ) |> 
          fct_relevel("other", after = Inf)
      ) |> 
      ggplot(aes(ep_number, n)) +
      geom_col(fill = teal) +
      scale_x_discrete(
        drop = FALSE, breaks = c(1, seq(5, 140, 5), 144) |> as.character()
      ) +
      scale_y_continuous(
        breaks = seq(0, 75, 5), expand = expansion(c(0, 0.05))
      ) +
      labs(
        x = "Episode (as Number in Series)",
        y = "Number of Scene Headings"
      ) +
      gg_theme +
      theme(axis.text.x = element_text(angle = 90))
  })
  
  output$scene_headings_tbl <- render_gt({
    scene_headings() |>
      count(season) |> 
      rename(scene_headings = n) |> 
      clean_col_names() |> 
      gt() |> 
      cols_align("center", 1) |> 
      cols_width("Season" ~ px(100)) |> 
      make_gt_interactive()
  })
  
# words -------------------------------------------------------------------
  
  output$rookie_boot_plot <- renderPlot(
    draw_rookie_boot_plot(input, output, rookie_boot_data(), n_seasons)
  )
  
  output$rookie_boot_tbl <- render_gt(
    write_rookie_boot_tbl(input, output, rookie_boot_data())
  )
  
  output$rookie_boot_writers_filter_writer <- renderUI({
    
    writers <- data()$ep_info |> 
      distinct(teleplay) |> 
      arrange(teleplay) |> 
      pull(teleplay)
    
    selectInput(
      "rookie_boot_writers_filter_writer",
      "Filter by Writer",
      choices = writers,
      multiple = TRUE
    )
    
  })
  
  output$rookie_boot_writers_tbl <- render_gt(
    write_rookie_boot_writers_tbl(input, output, rookie_boot_writers_data())
  )
  
  output$rookie_boot_writer_comp_tbl <- render_gt(
    write_rookie_boot_writer_comp_tbl(rookie_boot_writers_data())
  )
  
  output$rookie_boot_writer_comp_plot <- renderPlot(
    draw_rookie_boot_writer_comp_plot(rookie_boot_writers_data())
  )
  
  output$lyrics_plot <- renderPlot(draw_lyrics_plot(lyrics_data()))
  
  output$lyrics_tbl <- render_gt(write_lyrics_tbl(lyrics_data()))
  
  observe({
    updateSelectInput(
      session,
      "tf_idf_select_eps",
      choices = data()$episodes$ep_ID,
      selected = c("1x16", "5x22", "8x15")
    )
  })
  
  observe({
    if (length(input$tf_idf_select_eps) > 3) {
      feedbackWarning(
        inputId = "tf_idf_select_eps",
        text = "Select 3 or fewer episodes, or expand card to full screen to see x-axis labels clearly.",
        show = TRUE,
        color = dark_orange,
        icon = icon("exclamation-sign", lib = "glyphicon")
      )
    } else if (length(input$tf_idf_select_eps) == 0) {
      feedbackDanger(
        inputId = "tf_idf_select_eps",
        text = "Select at least one episode to see a TF-IDF plot.",
        show = TRUE,
        color = "red"
      )
    } else {
      hideFeedback("tf_idf_select_eps")
    }
    
  })
  
  tf_idf_random_eps <- reactive({
    req(input$tf_idf_n_eps)
    input$tf_idf_plot_new_sample
    random_episodes <- data()$episodes |> 
      slice_sample(n = input$tf_idf_n_eps) |> 
      pull(ep_ID)
    data()$tokens1_freq |> filter(ep_ID %in% random_episodes)
  })
  
  output$tf_idf_plot <- renderPlot(
    draw_tf_idf_plot(input, output, data()$tokens1_freq, tf_idf_random_eps)
  )
  
  output$police_titles_plot <- renderPlotly(
    draw_police_titles_plot(police_titles())
  )
  
  output$police_titles_tbl <- render_gt(
    write_police_titles_tbl(police_titles())
  )
  
  regular_call_signs <- reactive({
    middles <- c("adam", "lincoln", "metro", "william")
    filler_words <- c("uh", "um")
    data()$tokens3_raw |> 
      select(season, episode, type, starts_with("word")) |> 
      filter(type == "dialogue", word1 %in% 6:7) |> 
      filter(when_any(word2 %in% middles, word2 == "l")) |> 
      mutate(
        word2 = word2 |> str_to_title(),
        # "7-Adam-uh-19" in 4x2
        word3 = word3 |> replace_when(word3 == "uh" ~ "19"),
        incomplete = word3 %in% filler_words
      )
  })
  
  other_call_signs <- reactive({
    other_call_sign_patterns <- c(
      "(?:^|\\s)(?:Adam|Lincoln|L|RA)-\\d+",
      "(?:^|\\s)Air(ship)?[\\-\\s]\\d+"
    ) |> 
      str_flatten("|")
    
    data()$df_raw |> 
      filter(type == "dialogue") |> 
      select(season, episode, transcript) |> 
      filter(str_detect(transcript, other_call_sign_patterns)) |> 
      collect() |> 
      mutate(
        call_sign = str_extract_all(transcript, other_call_sign_patterns)
      ) |> 
      select(-transcript) |> 
      unnest_longer(call_sign) |> 
      mutate(call_sign = call_sign |> str_trim()) |> 
      separate_wider_delim(
        call_sign,
        delim = regex("[- ]"),
        names = c("word2", "word3")
      )
  })
  
  call_signs <- reactive({
    
    regular <- regular_call_signs() |> filter_out(word3 == "um")
    
    other <- other_call_signs()
    
    data <- bind_rows(regular, other) |> 
      mutate(word3 = word3 |> as.integer()) |> 
      left_join(
        data()$ep_info |> select(season, episode, teleplay),
        join_by(season, episode)
      )
    
  })
  
  call_signs_word_letter <- reactive({
    call_signs() |> 
      filter(str_detect(word2, "^(L|Ai)")) |> 
      count(teleplay, word2) |> 
      pivot_wider(names_from = word2, values_from = n, values_fill = 0) |> 
      relocate(L, .after = Lincoln) |> 
      relocate(Air, .after = Airship) |> 
      rename(writer = teleplay)
  })
  
  output$call_signs_plot <- renderPlotly(
    draw_call_signs_plot(input, output, call_signs())
  )
  
  output$call_signs_tbl <- render_gt(write_call_signs_tbl(call_signs()))
  
  output$call_signs_incomplete <- renderText(
    glue_call_signs_incomplete_text(regular_call_signs())
  )
  
  output$call_signs_word_letter_text <- renderText(
    glue_call_signs_word_letter_text(call_signs_word_letter())
  )
  
  output$call_signs_word_letter_tbl <- render_gt(
    write_call_signs_word_letter_tbl(call_signs_word_letter())
  )
  
# characters -------------------------------------------------------------
  
  output$char_selection <- renderUI({
    
    if (when_any(
      length(input$char_type_filter) == 2,
      length(input$char_type_filter) == 0
    )) {
      choices_vec <- list(
        Main = main_chars_vec(), Recurring = recurring_chars_vec()
      )
    }
    if (length(input$char_type_filter) == 1) {
      if ("main" %in% input$char_type_filter) {
        choices_vec <- main_chars_vec()
      }
      if ("recurring" %in% input$char_type_filter) {
        choices_vec <- recurring_chars_vec()
      }
    }
    selectInput(
      "char_select",
      "Filter by Character",
      choices = choices_vec,
      multiple = TRUE
    )
  })
  
  output$words_by_chars <- render_gt(write_words_by_chars_tbl(
      input, output, data()$tokens1_raw, filter_characters
  ))
  
  output$top6_plot <- renderPlotly(draw_top6_plot(input, output, top6_prop()))
  
  output$top6_tbl <- renderUI(
    top6_prop() |> 
      ungroup(sp4) |> 
      mutate(sp4 = sp4 |> str_to_title(), prop = prop * 100) |> 
      rename(character = sp4, words = n, proportion = prop) |> 
      select(-season_total) |> 
      clean_col_names() |> 
      gt() |> 
      fmt_number(c("Words"), decimals = 0) |> 
      fmt_number(last_col()) |> 
      tab_stubhead(label = "Season") |>
      make_gt_interactive() |> 
      collapse_gt_groups()
  )
  
  output$chars_gender_plot <- renderPlot({
    draw_chars_gender_plot(data()$characters_long)
  })
  
  output$filter_top6_stats_UI <- renderUI({
    selectInput(
      "filter_top6_stats_tbl",
      "Filter by Character",
      choices = top6() |> 
        mutate(last_name = str_to_title(last_name)) |> 
        arrange(last_name) |> 
        pull(last_name),
      multiple = TRUE
    )
  })
  
  output$top6_stats <- write_top6_summary_stats_tbl(input, output, top6_data())
  
  
# sentiments --------------------------------------------------------------
  
  output$sentiment_lexicons_tbl <- render_gt(
    write_sentiment_lexicons_tbl(input, output, afinn, bing, nrc)
  )
  
  output$character_sentiment_tbl <- render_gt(
    write_character_sentiment_tbl(
      input, top6_data, data()$snowball_stopwords, afinn, bing, nrc
    )
  )
  
  negation_words <- reactive({
    
    data <- data()$tokens2_raw |> 
      filter(type == "dialogue") |> 
      select(season, sp3:sp4, word1:word2) |>
      filter_out(word1 == word2) |>
      filter(str_detect(word1, glue("\\b({negation_pattern})\\b"))) |>
      count(word1, word2) |>
      inner_join(
        afinn() |> select(-c(sentiment, lexicon)), join_by(word2 == word)
      ) |>
      mutate(sentiment = n * sentiment_afinn) |> 
      rename(value = sentiment_afinn)
    
    n_negating_words <- length(negating_words)
    
    if (!length(input$select_negation_words) %in% c(0, n_negating_words)) {
      pattern <- input$select_negation_words |> str_flatten("|")
      data <- data |> 
        filter(str_detect(word1, glue("\\b({pattern})\\b")))
    }
    data |>   
      group_by(word1) |> 
      slice_max(order_by = abs(sentiment), n = 10)
    
  })
  
  output$negation_words_plot <- renderPlot(
    draw_negation_words_plot(negation_words())
  )
  
  output$negation_words_tbl <- render_gt(
    write_negation_words_tbl(input, negation_words())
  )
  
# ratings -----------------------------------------------------------------
  
  min_rating  <- reactive(ratings()$rating |> min())
  max_rating  <- reactive(ratings()$rating |> max())
  mean_rating <- reactive(ratings()$rating |> mean() |> round(1))
  
  output$lowest_rating  <- renderText(min_rating())
  output$highest_rating <- renderText(max_rating())
  output$average_rating <- renderText(mean_rating())
  
  output$lowest_rating_eps <- renderText(
    ratings() |> slice_min(rating) |> titles_to_string()
  )
  output$highest_rating_eps <- renderText(
    ratings() |> slice_max(rating) |> titles_to_string()
  )
  output$average_rating_eps <- renderText(
    ratings() |> filter(rating == round(mean(rating), 1)) |> titles_to_string()
  )
  
  output$ratings_plot <- renderPlot(
    draw_ratings_plot(input, output, ratings_dist())
  )
  
  output$ratings_animation <- renderPlot(make_ratings_animation(
    input, output, ratings_dist(), min_rating, max_rating
  ))
  
  output$ratings_tbl <- render_gt(write_ratings_tbl(input, output, ratings()))
  
  output$ratings_stats_plot <- renderPlot(
    draw_ratings_stats_plot(ratings_stats())
  )
  
  output$ratings_stats_tbl <- render_gt(
    write_ratings_stats_tbl(ratings_stats())
  )
  
  output$best_worst_eps_speakers <- renderPlot({
    draw_best_worst_eps_speakers_plot(
      data()$tokens1_raw, ratings, filter_characters
    )
  })
  
  viewers_stats_server("viewers_stats_home", viewers_stats)
  viewers_stats_server("viewers_stats_ER", viewers_stats)
  
  output$viewers_ratings_plot <- renderPlotly(
    draw_viewers_ratings_plot(ratings())
  )
  
  output$viewers_ratings_cor <- render_gt(
    get_viewers_ratings_cor(
      data()$episodes$US_viewers, ratings()$n_votes, ratings()$rating
    )
  )

# exp ---------------------------------------------------------------------
  
  lm1 <- reactive(lm(rating ~ prop + sp4, data = top6_word_ratings_data()))
  lm2 <- reactive(lm(rating ~ prop * sp4, data = top6_word_ratings_data()))
  
  output$words_rating_1lm_tbl <- render_gt(
    lm1() |> 
      broom::tidy() |> 
      gt() |> 
      fmt_number() |> 
      make_gt_interactive(page_size_default = 12)
  )
  
  output$words_rating_mod_tbl <- render_gt(
    lm2() |> 
      broom::tidy() |> 
      gt() |> 
      fmt_number() |> 
      make_gt_interactive(page_size_default = 12)
  )
  
  write_words_rating_lm_tbl(input, output, top6_word_ratings_data()) 
  
  output$words_rating_plot <- renderPlot({
    draw_words_rating_plot(top6_word_ratings_data())
  })
  
}

shinyApp(ui, server)
