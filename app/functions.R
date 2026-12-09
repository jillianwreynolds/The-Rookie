#' Remove paragraph tags from `markdown()` text
#'
#' Passes text to `shiny::markdown()`, removes the paragraph tags (which cause white space in a tooltip), and passes the resulting text to `HTML()`. Note: this function removes only the first paragraph tag and only the last paragraph tag, which may be problematic if `text` includes more than one paragraph.
#' @param text Text using markdown format.
#'
#' @returns HTML for provided text.
#' @export
#'
#' @examples
#' inline_markdown("*Here* is some **markdown**.")
inline_markdown <- function(text) {
  
  text |> markdown() |> str_remove("^<p>") |> str_remove("</p>$") |> HTML()
  
}

#' Get column of episode titles as a string
#'
#' Cleans episode title column, pulls the column, and flattens the vector into a string.
#' @param tbl A tibble containing episode titles and ratings.
#'
#' @returns
#' @export
#'
#' @examples
titles_to_string <- function(tbl) {
  tbl |>
    mutate(string = str_c(title, " (", season, "x", episode, ")")) |>
    pull(string) |>
    str_flatten_comma(last = ", and ")
}

#' Extract season and episode from ep_ID
#'
#' @param data A data frame with an `ep_ID` column.
#' @param rm_cols If `FALSE`, the default, ep_ID is not removed from the output.
#'
#' @returns A data frame with a season column and an episode column.
#' @export
#'
#' @examples
#' tibble(ep_ID = c("1x16", "5x22", "8x15")) |> separate_ep_ID_col()
separate_ep_ID_col <- function(data, rm_cols = FALSE) {
  
  data |> 
    separate_wider_delim(
      ep_ID, "x", names = c("season", "episode"), cols_remove = rm_cols
    ) |> 
    mutate(across(c(season, episode), as.integer))
  
}

#' Clean column names for presentation
#'
#' Replaces underscores with spaces and converts column names to title cases.
#' @param tbl The table with columns to be cleaned.
#' @param ... 
#'
#' @returns
#' @export
#'
#' @examples
#' tibble(first_name = c("Lucy", "Tim"), last_name  = c("Chen", "Bradford")) |> 
#'   clean_col_names()
clean_col_names <- function(data) {
  cols <- colnames(data)
  out <- data |> 
    rename_with(\(x) {
      x |> 
        str_replace_all("_", " ") |> 
        str_to_title() |> 
        str_replace("(?<= )Of(?= )", "of") |> 
        str_replace("(?<= )Per(?= )", "per") |> 
        str_replace("(?<= )In(?= )", "in")
    })
  if ("n" %in% cols) {
    out <- out |> rename(n = N)
  }
  out
}

#' Create character column
#'
#' @param data A table with first and last name columns.
#' @param ... Columns to unite.
#' @param rm Logical for whether to remove the input columns from output.
#'
#' @returns
#' @export
#'
#' @examples
#' tibble(
#'   first = c("Lucy", "Angela", "Nyla"),
#'   last = c("Chen", "Lopez", "Harper"),
#'   x = 1:3
#' ) |> 
#' create_chars_col(first, last)
create_chars_col <- function(data, ..., rm = FALSE) {
  
  data |> 
    unite(col = "character", ..., sep = " ", remove = rm, na.rm = TRUE)
}

#' Clean a column of first and last names
#'
#' Replaces all underscores with spaces and converts values to title case.
#' @param data The data with the column to clean.
#'
#' @returns
#' @export
#'
#' @examples
#' tibble(character = c("LUCY CHEN", "SEAN_DEL_MONTE")) |> clean_chars_col()
clean_chars_col <- function(data) {
  
  data |> 
    mutate(character = character |> str_replace_all("_", " ") |> str_to_title())
  
}

#' Wrap insight::format_value()
#'
#' Wraps `insight::format_value()` and sets `big_mark = ","`.
#' @param x Numeric value.
#' @param big_mark A string to insert as thousands separator.
#' @param ... 
#'
#' @returns A formatted string.
#' @export
#'
#' @examples
#' fmt_value(1234)
fmt_value <- function(x, digits = 2, big_mark = ",", ...) {
  
  format_value(
    x,
    digits = digits,
    big_mark = big_mark,
    ...
  )
  
}

filter_rookie_boot <- function(data) {
  
  data |> 
    filter(when_any(
      str_detect(word, "rookie\'?s?\'?"),
      str_detect(word, "^boot\'?s?\'?$")
    )) |> 
    mutate(word = fct_collapse(
      word,
      boot = c("boot", "boot's", "boots"),
      rookie = c("rookie", "rookie's", "rookies"),
      other_level = "other"
    )) |> 
    filter_out(word == "other")
  
}

#' Wrapper for `gt::opt_interactive()`
#'
#' @param data 
#' @param search Logical value to pass to `use_search`.
#' @param pages Logical value to pass to `use_pagination`.
#' @param page_size_select Logical value to pass to `use_page_size_select`.
#' @param page_sizes A numeric vector to pass to `page_size_values`.
#' @param pagination_type If `NULL`, the default, `opt_interactive` will use `pagination_type = "jump"` if the `gt` table is more than 60 rows and `pagination_type = "numbers` otherwise. Alternatively, provide a string to pass to `pagination_type`.
#' @param highlight Logical value to pass to `use_highlight`.
#' @param ... Other arguments to pass to `gt::opt_interactive()`.
#'
#' @returns
#' @export
#'
#' @examples
#' tibble(x = 1:15, y = LETTERS[1:15]) |> 
#'   gt() |> 
#'   make_gt_interactive(search = TRUE)
#'  tibble(x = c(1, 2, 3), y = LETTERS[1:3], z = letters[1:3]) |> 
#'    gt() |> 
#'    make_gt_interactive()
#'  tibble(
#'    x = c(rep(1, 5), rep(2, 5), rep(3, 5)),
#'    y = LETTERS[1:15],
#'    z = letters[1:15]
#'  ) |> 
#'    group_by(x) |> 
#'    gt() |> 
#'    make_gt_interactive()
make_gt_interactive <- function(
    data,
    search            = FALSE,
    pagination        = NULL,
    page_size_select  = TRUE,
    page_size_default = 10,
    page_sizes        = c(5, seq(10, 40, 10)),
    pagination_type   = NULL,
    highlight         = TRUE,
    ...  
) {
  
  n_groups <- data[["_row_groups"]] |> length()
  n_rows   <- if (n_groups > 0) n_groups else data[["_data"]] |> nrow()
  
  if (is.null(pagination)) {
    if (n_rows <= page_size_default) {
      pagination <- FALSE
    } else {
      pagination <- TRUE
    }
  }
  
  if (is.null(pagination_type)) {
    n_rows <- data[["_data"]] |> nrow()
    if (n_rows > 60) {
      pagination_type <- "jump"
    } else {
      pagination_type <- "numbers"
    }
  }
  
  opt_interactive(
    data                 = data,
    use_search           = search,
    use_highlight        = highlight,
    use_pagination       = pagination,
    use_page_size_select = page_size_select,
    page_size_default    = page_size_default,
    page_size_values     = page_sizes,
    pagination_type      = pagination_type,
    ...
  )
  
}


# Modified SamR's function from https://stackoverflow.com/questions/79630221/gt-groupname-col-option-initially-closed

#' Collapsed groups as default
#'
#' When data is grouped, add `collapse_gt_groups()` to the end of the pipe so that the groups are collapsed by default. Use requires `renderUI` in server and `uiOutput` in UI because it returns an `htmltools` tag object.
#' @param gt_tbl A `gt_tbl`.
#'
#' @returns A `gt_tbl` as an htmltools tag object; use `renderUI` in server and `uiOutput` in UI.
#' @export
#'
#' @examples
#' \dontrun{
#' tibble(
#'  x = rep(1:3, each = 5),
#'  letters = letters[1:15],
#'  LETTERS = LETTERS[1:15]
#' ) |> 
#' group_by(x) |> 
#'   gt() |> 
#'   make_gt_interactive() |> 
#'   collapse_gt_groups()
#' }
collapse_gt_groups <- function(gt_tbl) {
  gt_tbl <- gt:::as.tags.gt_tbl(gt_tbl)
  gt_tbl$children <- lapply(
    gt_tbl$children,
    \(l) {
      target <- l$x$tag$attribs$defaultExpanded
      if (!is.null(target)) {
        l$x$tag$attribs$defaultExpanded <- FALSE
      }
      l
    }
  )
  gt_tbl
}

#' Pass widths to `grid_template_columns` argument of `css()`
#'
#' @param string 
#'
#' @returns
#' @export
#'
#' @examples
#' \dontrun{
#' layout_column_wrap(
#'  card("A"),
#'  card("B"),
#'  style = css_cols("1fr 3fr")
#' )
#' }
css_cols <- function(string) {
  
  css(grid_template_columns = string)
  
}
