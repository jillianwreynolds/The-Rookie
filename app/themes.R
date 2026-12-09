# bs ----------------------------------------------------------------------

rookie_theme <- bs_theme(
  version = 5,
  bootswatch = "cosmo",
  primary = dark_teal,
  secondary = teal
) |>
  bs_add_variables(
    "headings-color" = dark_teal,
    "link-color"     = teal,
    "code-color"     = code_color
  )

# ggplot ------------------------------------------------------------------

gg_theme <- theme_light() +
  theme(
    axis.title   = element_text(size = 15),
    axis.text    = element_text(size = 14),
    legend.title = element_text(size = 14),
    legend.text  = element_text(size = 13)
  )

gg_facet_strips <- function(fill = dark_teal, color = "white", size = 14) {
  theme(
    strip.text = element_text(size = size, color = color),
    strip.background = element_rect(fill = fill)
  )
}

# plotly ------------------------------------------------------------------

#' Set `plotly::config()` arguments
#'
#' A wrapper function for `plotly::config()` that sets alternate default values for certain arguments.
#' @param p A plotly object.
#' @param logo Logical for whether to show logo.
#' @param mode_bar Logical for whether to show mode bar.
#' @param axis_drag_handles Logical for whether to show little arrows at the corners of the plot.
#' @param ... Other arguments passed to `plotly::config()`.
#'
#' @returns A configured plotly object.
#' @export
#'
#' @examples
#' df   <- tibble(x = 1:15, y = 6:20)
#' plot <- ggplot(df, aes(x, y)) + geom_point()
#' plot |> ggplotly() |> plotly_config()
plotly_config <- function(
    p,
    logo = FALSE,
    mode_bar = FALSE,
    axis_drag_handles = FALSE, ...
) {
  p |> 
    config(
      displaylogo = logo,
      displayModeBar = mode_bar,
      showAxisDragHandles = axis_drag_handles,
      ...
    )
}

#' Set default values for `plotly::layout()`
#'
#' The function body lists arguments to pass to `plotly::layout()`.
#' @param p A plotly object.
#' @param ... Arguments passed to `plotly::layout()`.
#'
#' @returns A plotly object with modified layout.
#' @export
#'
#' @examples
#' df   <- tibble(x = 1:15, y = 6:20)
#' plot <- ggplot(df, aes(x, y)) + geom_point()
#' plot |> ggplotly() |> plotly_config() |> plotly_layout()
plotly_layout <- function(p, legend_clicks = TRUE, ...) {
  
  defaults <- list(
    dragmode = FALSE,
    hoverlabel = list(align = "left"),
    xaxis  = list(
      title = list(font = list(size = 14)), tickfont = list(size = 12)
    ),
    yaxis  = list(
      title = list(font = list(size = 14)), tickfont = list(size = 12)
    ),
    legend = list(
      title = list(font = list(size = 13)), font = list(size = 12.5)
    )
  )
  
  if (!legend_clicks) {
    defaults$legend <- modifyList(
      defaults$legend,
      list(itemclick = FALSE, itemdoubleclick = FALSE, groupclick = FALSE)
    )
  }
  
  args <- modifyList(defaults, list(...))
  do.call(layout, c(list(p), args))
  
}
