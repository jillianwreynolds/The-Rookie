# exp transcripts, lines --------------------------------------------------

transcripts_html$transcript[41] |> peek_match("totally playing mind games", before = 104)

transcripts |> pull(html) |> 
  nth(100) |> 
  peek_match("I'm gonna win for you", before = 70, after = 140)

transcripts_lines |>
  select(season, episode, transcript) |>
  # filter(season == 8, episode == 15) |>
  filter(str_detect(transcript, "SIMON")) |> 
  collect()

transcripts_lines |>
  select(season, episode, transcript) |>
  # filter(season == 2, episode == 16) |>
  collect() |>
  peek_rows(transcript, "advised Adam", fmt = "g", after = 2)
  # peek_rows(transcript, "7-[^AL].*?-.{1,}", fmt = "g", after = 2)

transcripts_clean |> 
  select(season, episode, line, type, speaker, speaker_note, transcript) |> 
  filter(season == 8, episode == 15) |>
  collect() |> 
  peek_rows(speaker, "INTERVIEWER", fmt = "g", before = 2, after = 2)


# test cleaning functions -------------------------------------------------

test |> 
  select(season, episode, type, scene_type, transcript) |>
  # select(season:transcript) |> select(-c(title, pdf, html)) |> 
  # filter(season == 2) |> 
  # filter(season == 1, episode == 1) |>
  # filter(type == "scene_heading") |> 
  collect() |> 
  # filter(str_detect(transcript, "INT(?![.])"))
  # collect() |> 
  peek_rows(transcript, "Cello Suite No", fmt = "g")

test2 |> 
  select(season, episode, type, speaker, speaker_note, transcript) |>
  # filter(season == 2) |> 
  filter(season == 1, episode == 16) |>
  collect() |> 
  peek_rows(transcript, "LATER", fmt = "g")

test3 |> 
  select(season, episode, type, speaker, speaker_note, transcript) |>
  # filter(season == 2) |> 
  # filter(season == 2, episode == 10) |>
  collect() |> 
  peek_rows(transcript, "Cello", fmt = "g")

test3a |> 
  select(season, episode, type, speaker, speaker_note, transcript) |>
  # filter(season == 2) |> 
  # filter(season == 2, episode == 16) |>
  collect() |> 
  peek_rows(transcript, "Cello", fmt = "g")

test4 |> 
  select(season, episode, type, speaker, speaker_note, transcript) |>
  # filter(season == 2) |> 
  # filter(season == 2, episode == 16) |>
  collect() |> 
  peek_rows(transcript, "Cello", fmt = "g")

test4 |> 
  select(season, episode, type, speaker, speaker_note, transcript) |>
  # filter(season == 1) |>
  # filter(season == 2, episode == 10) |>
  # filter(type == "dialogue") |>
  # filter(str_detect(speaker, "RUTH")) |>
  # filter(str_detect(speaker, ",|&|\\s(?i)and\\s|/")) |> 
  # filter(str_detect(transcript, "DB on scene")) |> 
  collect() |> 
  peek_rows(transcript, "Cello", before = 2)
  # gt()

test4a |> 
  select(season, episode, type, speaker, speaker_note, transcript) |>
  collect() |> 
  peek_rows(transcript, "Cello", before = 2)

test4b |> 
  select(season, episode, type, speaker, speaker_note, transcript) |>
  collect() |> 
  peek_rows(transcript, "Cello", before = 2)

test5 |> 
  select(season, episode, type, speaker, speaker_note, transcript) |>
  # filter(season == 1) |>
  # filter(season == 2, episode == 10) |>
  # filter(type == "dialogue") |>
  # filter(str_detect(transcript, "catching up on")) |>
  # filter(str_detect(speaker, ",|&|\\s(?i)and\\s|/")) |> 
  collect() |> 
  peek_rows(transcript, "Cello")
  # gt()

test6 |> 
  # select(season, episode, type, speaker, speaker_note, transcript) |>
  select(season:transcript) |> 
  # filter(season == 1) |>
  # filter(season == 1, episode == 16) |>
  # filter(type == "italics") |>
  # filter(str_detect(transcript, "^[^<]")) |>
  # collect() |> gt()
  collect() |>
  peek_rows(speaker, "\\s(?i)and\\s")

test7 |> 
  select(season:transcript) |> 
  # filter(season == 1, episode == 1) |> 
  filter(type == "caption") |>
  collect()
  # collect() |>
  # peek_rows(transcript, "(?i)HI-RISE", after = 2)

# transcripts as arrow / df_raw -------------------------------------------

transcripts |> 
  select(ep_number, season, episode, html) |> 
  filter(str_detect(html, "(?i)Gennifer")) |> 
  collect()

transcripts |> pull(html) |> 
  nth(78) |> 
  peek_match("GENNIFER", before = 70, after = 140)

df_raw |> 
  select(season, episode, type, sp3:sp4, transcript) |> 
  # filter(season == 6) |>
  # filter(season == 2, episode == 11) |>
  collect() |> 
  peek_rows(transcript, "(?:^|\\s)Lincoln\\s\\d+")

df_raw |> 
  filter(type == "dialogue") |> 
  select(season, episode, sp3:sp4, transcript) |> 
  collect() |> 
  filter(str_detect(transcript, "(?i)code")) |>
  filter(str_detect(transcript, "\\b5\\b")) |>
  gt()
  
