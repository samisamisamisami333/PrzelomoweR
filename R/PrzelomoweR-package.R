#' PrzelomoweR: porownawcze liczenie wskaznikow przelomowosci
#'
#' Pakiet wyznacza wskazniki przelomowosci publikacji w postaci zdefiniowanej
#' w opisie zbioru CrossDI (Xu, Wang, An i Liu, 2025): klasyczny indeks
#' \eqn{DI} liczony wzgledem sumy zbiorow zrodel publikacji oraz miary
#' destabilizacji \eqn{D} i konsolidacji \eqn{C} usredniane po pojedynczych
#' zrodlach. Zachowuje licznosci i wyniki czastkowe dla kazdego zrodla,
#' raportuje kompletnosc danych i porownuje bazy cytowan na wspolnym zbiorze
#' celow i wspolnym oknie cytowan.
#'
#' Sciezka analizy:
#' \itemize{
#'   \item \code{\link{przygotuj_cytowania}} buduje siec z tabel krawedzi,
#'     publikacji i dopasowania celow miedzy bazami,
#'   \item \code{\link{oblicz_di}} wyznacza indeks globalny,
#'   \item \code{\link{oblicz_skladowe}} wyznacza indeks globalny oraz
#'     licznosci i udzialy dla kazdego zrodla wraz z miarami \eqn{D} i \eqn{C},
#'   \item \code{\link{porownaj_bazy}} zestawia bazy na wspolnych celach,
#'   \item \code{\link{generuj_bazy}} tworzy siec o znanej strukturze
#'     i jej wersje o ograniczonym pokryciu.
#' }
#'
#' @references Xu, S., Wang, C., An, X., Liu, J. (2025). CrossDI:
#'   A comprehensive dataset crossing three databases for calculating
#'   disruption indexes. Scientific Data. \doi{10.1038/s41597-025-06232-w}
#'
#'   Funk, R. J., Owen-Smith, J. (2017). A dynamic network measure of
#'   technological change. Management Science, 63(3), 791--817.
#'   \doi{10.1287/mnsc.2015.2366}
#'
#' @keywords internal
"_PACKAGE"
