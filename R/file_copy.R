#' Copy file in data/ to app/ and root
#'
#' Copies a file from data/ to app/ for use in Shinylive app and to root for testing Shiny app locally.
#' @param path The path of a file to copy.
#'
#' @returns
#' @export
#'
#' @examples
#' \dontrun{
#' file_copy("path/to/file")
#' }
file_copy <- function(path) {
  
  base_path <- str_extract(path, "(?<=/).+")
  app_path <- str_c("app/", base_path)
  
  file.copy(path, app_path,  overwrite = TRUE)
  file.copy(path, base_path, overwrite = TRUE)
  
}
