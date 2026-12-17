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
df_raw           <- open_dataset(df_raw)
df_clean         <- open_dataset(df_clean)



tar_load(matches("^tokens_"))
tar_load(tokens_1_raw)
tar_load(tokens_2_raw)
tar_load(matches("tokens.+raw"))
tokens1_raw <- open_dataset(tokens_1_raw)
tokens2_raw <- open_dataset(tokens_2_raw)
tokens3_raw <- open_dataset(tokens_3_raw)

tar_load(spacy)
spacy <- open_dataset(spacy)

tar_load(episodes_table)
episodes_table <- open_dataset(episodes_table)

tar_load(snowball_stopwords_parqeut)
snowball_stopwords <- arrow::read_parquet(snowball_stopwords_parqeut)

tar_load(sentiments)
sentiments <- open_dataset(sentiments)

# old ---------------------------------------------------------------------

tar_load(transcripts_lines)
tar_load(transcripts_clean)
transcripts_lines <- open_dataset("data/transcripts_lines.parquet", format = "parquet")
transcripts_clean <- open_dataset(transcripts_clean)
