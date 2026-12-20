#' Przykladowa siec cytowan w czterech bazach
#'
#' Siec o znanej strukturze dla 10 celow, po 8 zrodel i 100 prac
#' pozniejszych na cel, w czterech umownych bazach o roznym pokryciu.
#' Zbior wygenerowany funkcja \code{\link{generuj_bazy}} w skrypcie
#' \code{data-raw/generuj_dane.R}.
#'
#' @format Lista z elementami:
#' \describe{
#'   \item{krawedzie}{ramka danych z kolumnami \code{baza},
#'     \code{cytujacy}, \code{cytowany}}
#'   \item{publikacje}{ramka danych z kolumnami \code{baza}, \code{id},
#'     \code{rok}}
#'   \item{dopasowanie}{ramka danych z kolumnami \code{cel}, \code{baza},
#'     \code{id}}
#'   \item{cele}{wektor identyfikatorow celow}
#'   \item{prawda}{licznosci i miary pelnej sieci dla obu konwencji poczatku
#'     okna (okno 5 lat)}
#'   \item{usuniete}{krawedzie usuniete w bazach o ograniczonym pokryciu}
#'   \item{parametry}{argumenty generatora i wylosowane parametry celow}
#' }
#'
#' @source Dane symulowane, \code{data-raw/generuj_dane.R}.
#'
#' @examples
#' table(bazy_przyklad$krawedzie$baza)
#' head(bazy_przyklad$prawda)
"bazy_przyklad"
