tar_load(matches("^main_chars_[lw]"))
tar_load(matches("^recurring_chars_[lw]"))
tar_load(matches("^crossover_chars_[lw]"))
tar_load(notable_guest_chars)
tar_load(matches("characters_[lw]"))
tar_load(characters)
tar_load(lookup_chars)


tar_load(transcripts_html)
tar_load(transcripts_html)

tar_load(transcripts)
transcripts <- open_dataset(transcripts)


tar_load(starts_with("df"))
df_raw           <- open_dataset("data/df_raw.parquet")
df_clean         <- open_dataset(df_clean)



tar_load(matches("^tokens_"))
tar_load(tokens_1_raw)
tar_load(tokens_2_raw)
tar_load(matches("tokens.+raw"))
tokens1_raw <- open_dataset(tokens_1_raw)
tokens2_raw <- open_dataset(tokens_2_raw)
tokens3_raw <- open_dataset("data/tokens3_raw.parquet")

tokens1_freq <- open_dataset("data/tokens1_bind_freq.parquet")

tar_load(spacy)
spacy <- open_dataset(spacy)

tar_load(episodes_table)
episodes_table <- open_dataset(episodes_table)

snowball_stopwords <- read_parquet("data/snowball_stopwords.parquet")

sentiments <- read_parquet("data/sentiments.parquet")

# old ---------------------------------------------------------------------

transcripts_lines <- open_dataset("data/transcripts_lines.parquet")
transcripts_clean <- open_dataset("data/transcripts_clean.parquet")
