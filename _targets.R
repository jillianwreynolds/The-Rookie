library(targets)
library(tarchetypes)
library(arrow)
library(gt)
library(spacyr)

tar_option_set(
  packages = c("tidyverse"),
  error = "trim"
)

tar_source()

token_values <- expand_grid(
  tibble(version = c("raw", "clean")),
  tibble(n = c(NA, 2, 3))
) |> 
  mutate(
    token = if_else(is.na(n), "words", "ngrams"),
    ngram = case_when(is.na(n) ~ 1, n == 2 ~ 2, n == 3 ~ 3),
    suffix = if_else(
      is.na(n), str_c("1_", version), str_c(ngram, "_", version)
    ),
    base_path = str_c("tokens", ngram, "_", version, ".parquet"),
    path = str_c("data/", base_path),
    df = map(version, \(v) sym(paste0("df_", v)))
  )

list(
  

# Data: Wikipedia ---------------------------------------------------------

  tar_target(
    main_chars_parquet, "data/Wikipedia/characters.parquet", format = "file"
  ),
  tar_target(
    recurring_chars_parquet,
    "data/Wikipedia/recurring_characters.parquet",
    format = "file"
  ),
  tar_target(
    crossover_characters_txt,
    "data/Wikipedia/crossover_characters.txt",
    format = "file"
  ),
  tar_target(
    notable_guests_txt,
    "data/Wikipedia/notable_guests.txt",
    format = "file"
  ),
  tar_target(
    episodes_table_parquet,
    "data/Wikipedia/episodes_table_parquet.parquet",
    format = "file"
  ),
  tar_target(
    episodes_table,
    {
      episodes_table_parquet |> 
        read_parquet() |> 
        clean_episodes_table() |> 
        write_parquet("data/Wikipedia/episodes_table.parquet")
      file.copy(
        "data/Wikipedia/episodes_table.parquet",
        "app/episodes_table.parquet",
        overwrite = TRUE
      )
      file.copy(
        "data/Wikipedia/episodes_table.parquet",
        "episodes_table.parquet",
        overwrite = TRUE
      )
      "data/Wikipedia/episodes_table.parquet"
    },
    format = "file"
  ),


# Data: episode ratings ---------------------------------------------------

  tar_target(
    episode_ratings_data, "data/episode_ratings_data.parquet", format = "file"
  ),
  tar_target(
    episode_ratings,
    clean_episode_ratings(episode_ratings_data |> read_parquet())
  ),
  tar_target(
    episode_ratings_parqeut,
    {
      episode_ratings |> 
        write_parquet("data/episode_ratings.parquet")
      file.copy(
        "data/episode_ratings.parquet",
        "app/episode_ratings.parquet"
      )
      file.copy(
        "data/episode_ratings.parquet",
        "episode_ratings.parquet"
      )
      "data/episode_ratings.parquet"
    },
    format = "file"
  ),
  

# Data: other -------------------------------------------------------------

  tar_target(
    snowball_stopwords_parqeut,
    {
      bind_rows(
        tidytext::stop_words |> filter(lexicon == "snowball"),
        tidytext::stop_words |> 
          filter(lexicon == "snowball") |> 
          mutate(word = word |> str_to_title())
      ) |> 
        write_parquet("data/snowball_stopwords.parquet")
      file.copy(
        "data/snowball_stopwords.parquet",
        "app/snowball_stopwords.parquet"
      )
      file.copy(
        "data/snowball_stopwords.parquet",
        "snowball_stopwords.parquet"
      )
      "data/snowball_stopwords.parquet"
    },
    format = "file"
  ),
  tar_target(
    sentiments,
    {
      path <- "data/sentiments.parquet"
      combine_sentiment_lexicons() |> 
        write_parquet(path)
      file_copy(path)
      path
    },
    format = "file"
  ),
  

# Wikipedia cast and character lists --------------------------------------

  tar_target(main_chars_wide, create_main_chars_wide(main_chars_parquet)),
  tar_target(main_chars_long, create_main_chars_long(main_chars_wide)),
  tar_target(
    recurring_chars_long, create_recurring_chars_long(recurring_chars_parquet)
  ),
  tar_target(
    recurring_chars_wide, create_recurring_chars_wide(recurring_chars_long)
  ),
  tar_target(
    crossover_chars_long,
    create_crossover_chars_long(crossover_characters_txt)
  ),
  tar_target(
    crossover_chars_wide,
    create_crossover_chars_wide(crossover_chars_long)
  ),
  tar_target(
    notable_guest_chars, create_notable_guest_chars(notable_guests_txt)
  ),
  tar_target(
    characters_long,
    create_characters_long(
      main_chars_long,
      recurring_chars_long,
      crossover_chars_long,
      notable_guest_chars
    ) |> 
      add_gender_column()
  ),
  tar_target(
    characters_long_parquet,
    {
      characters_long |> write_parquet("data/characters_long.parquet")
      file.copy(
        "data/characters_long.parquet",
        "app/characters_long.parquet",
        overwrite = TRUE
      )
      file.copy(
        "data/characters_long.parquet",
        "characters_long.parquet",
        overwrite = TRUE
      )
      "data/characters_long.parquet"
    },
    format = "file"
  ),
  tar_target(characters_wide, create_characters_wide(characters_long)),
  tar_target(characters, create_characters(characters_long)),
  tar_target(
    characters_parquet,
    {
      characters |> write_parquet("data/characters_parquet.parquet")
      file.copy(
        "data/characters_parquet.parquet",
        "app/characters_parquet.parquet",
        overwrite = TRUE
      )
      file.copy(
        "data/characters_parquet.parquet",
        "characters_parquet.parquet",
        overwrite = TRUE
      )
      "data/characters_parquet.parquet"
    },
    format = "file"
  ),
  tar_target(lookup_chars, create_lookup_chars(characters)),
  
# Data: transcripts -------------------------------------------------------

  tar_target(
    transcript_list,
    list.files("data/", pattern = "\\.pdf$", recursive = TRUE)
  ),
  tar_target(
    transcripts_pdf, read_pdfs(transcript_list), packages = "pdftools"
  ),
  tar_target(
    transcripts_html, parse_episode_html(), packages = c("rvest", "xml2")
  ),
  tar_target(
    transcripts,
    {
      join_pdf_html(transcripts_pdf, transcripts_html) |> 
        write_parquet("data/transcripts.parquet")
      "data/transcripts.parquet"
    },
    format = "file"
  ),
  tar_target(
    transcripts_parquet,
    {
      path <- "data/transcripts_parquet.parquet"
      transcripts |>
        read_parquet() |> 
        select(-c(pdf, html)) |>
        left_join(
          episodes_table |> read_parquet() |> select(-c(ep_number, title)),
          join_by(season, episode)
        ) |> 
        write_parquet(path)
      file_copy(path)
      path
    },
    format = "file"
  ),

# Process transcripts -----------------------------------------------------

  tar_target(
    df_raw,
    {
      transcripts |>
        read_parquet() |>
        run_cleaning_pipe(char_lookup = lookup_chars) |>
        left_join(
          episodes_table |> read_parquet() |> select(-c(ep_number, title)),
          join_by(season, episode)
        ) |> 
        write_parquet("data/df_raw.parquet")
      file.copy("data/df_raw.parquet", "app/df_raw.parquet", overwrite = TRUE)
      file.copy("data/df_raw.parquet", "df_raw.parquet", overwrite = TRUE)
      "data/df_raw.parquet"
    },
    format = "file"
  ),
  # tar_target(
  #   df_clean,
  #   {
  #     transcripts |>
  #       read_parquet() |>
  #       run_cleaning_pipe(clean = TRUE, char_lookup = lookup_chars) |>
  #       left_join(
  #         episodes_table |> read_parquet() |> select(-c(ep_number, title)),
  #         join_by(season, episode)
  #       ) |>
  #       write_parquet("data/df_clean.parquet")
  #     file.copy(
  #       "data/df_clean.parquet", "app/df_clean.parquet", overwrite = TRUE
  #     )
  #     file.copy("data/df_clean.parquet", "df_clean.parquet", overwrite = TRUE)
  #     "data/df_clean.parquet"
  #   },
  #   format = "file"
  # ),
  tar_map(
    values = token_values |> filter_out(n == 3) |> filter(version == "raw"),
    names = suffix,
    unlist = TRUE,
    tar_target(
      tokens,
      {
        read_parquet(df) |>
          unnest_transcripts(token = token, n = n) |>
          write_parquet(path)
        file.copy(path, str_c("app/", base_path), overwrite = TRUE)
        file.copy(path, base_path, overwrite = TRUE)
        path
      },
      format = "file"
    )
  ),
  # tar_target(
  #   spacy,
  #   {
  #     df_raw |> 
  #       read_parquet() |> 
  #       use_spacy_parse() |> 
  #       write_parquet("data/spacy.parquet")
  #     file.copy("data/spacy.parquet", "spacy.parquet", overwrite = TRUE)
  #     file.copy("data/spacy.parquet", "app/spacy.parquet", overwrite = TRUE)
  #     "data/spacy.parquet"
  #   },
  #   format = "file"
  # )


# Derived data ------------------------------------------------------------
  
  tar_target(
    tokens1_bind_freq,
    {
      tokens_1_raw |> 
        read_parquet() |> 
        bind_freq1() |> 
        write_parquet("data/tokens1_bind_freq.parquet")
      file.copy(
        "data/tokens1_bind_freq.parquet",
        "app/tokens1_bind_freq.parquet",
        overwrite = TRUE
      )
      file.copy(
        "data/tokens1_bind_freq.parquet",
        "tokens1_bind_freq.parquet",
        overwrite = TRUE
      )
      "data/tokens1_bind_freq.parquet"
    },
    format = "file"
  )

)
