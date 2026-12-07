draw_tf_idf_plot <- function(input, output, data, tf_idf_random_eps) {
  
  if (input$tf_idf_plot_opt == "default") {
    data <- data |> 
      filter(ep_ID %in% c("1x16", "5x22", "8x15"))
  }
  if (input$tf_idf_plot_opt == "select") {
    req(input$tf_idf_select_eps)
    data <- data |> 
      filter(ep_ID %in% input$tf_idf_select_eps)
  }
  if (input$tf_idf_plot_opt == "random") {
    req(input$tf_idf_n_eps)
    data <- tf_idf_random_eps()
  }
  
  n_episodes <- data |> distinct(ep_ID) |> nrow()
  
  n_cols <- if (n_episodes <=3) 1 else NULL
  
  data |> 
    arrange(season, episode) |> 
    mutate(ep_ID = fct_inorder(ep_ID)) |> 
    slice_max(tf_idf, n = 15, by = ep_ID) |> 
    ggplot(aes(fct_reorder(word, tf_idf), tf_idf, fill = ep_ID)) +
    geom_col(show.legend = FALSE) +
    facet_wrap(~ ep_ID, ncol = n_cols, scales = "free_y") +
    scale_y_continuous(expand = expansion(c(0, 0.05))) +
    scale_fill_viridis_d() +
    labs(x = "Term", y = "TF-IDF") +
    coord_flip() +
    gg_theme +
    theme(plot.margin = margin(5.5, 10, 5.5, 5.5)) +
    gg_facet_strips()
  
}
