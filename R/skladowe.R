#' Destabilizacja i konsolidacja liczone po zrodlach
#'
#' Dla kazdego zrodla \eqn{i = 1, \ldots, n} publikacji \eqn{p} funkcja
#' liczy \eqn{NF_i = |F \setminus B_i|}, \eqn{NB_i = |F \cap B_i|},
#' \eqn{NR_i = |B_i \setminus F|} oraz \eqn{T_i = NF_i + NB_i + NR_i}, a
#' nastepnie srednie o rownych wagach zrodel:
#' \deqn{D = \frac{1}{n}\sum_{i=1}^{n}\frac{NF_i}{T_i}, \qquad
#'       C = \frac{1}{n}\sum_{i=1}^{n}\frac{NB_i}{T_i}.}
#'
#' \eqn{D} jest srednim udzialem prac cytujacych publikacje bez danego
#' zrodla, a \eqn{C} srednim udzialem prac cytujacych publikacje razem ze
#' zrodlem. Roznica \eqn{D - C} nie jest w ogolnosci rowna indeksowi
#' globalnemu \eqn{DI}: dla \eqn{F = \{a, b\}}, \eqn{B_1 = \{a, c\}},
#' \eqn{B_2 = \{d\}} jest \eqn{DI = 0}, a \eqn{D - C = 1/3}.
#'
#' Zrodlo z \eqn{T_i = 0} (brak prac cytujacych publikacje i brak prac
#' cytujacych zrodlo w oknie) ma udzialy niezdefiniowane. Podstawowe
#' \eqn{D} i \eqn{C} sa wtedy \code{NA}, bez zmiany mianownika \eqn{n}.
#' Kolumny \code{D_okreslone} i \code{C_okreslone} podaja srednie po
#' zrodlach z \eqn{T_i > 0}, czyli konwencje kodu autorow zbioru CrossDI,
#' a kolumna \code{zrodla_wylaczone} liczbe pominietych zrodel.
#'
#' @inheritParams oblicz_di
#'
#' @return Obiekt klasy \code{przelomowosc} ze skladnikami:
#'   \describe{
#'     \item{globalne}{tabela indeksu globalnego, jak w
#'       \code{\link{oblicz_di}}}
#'     \item{po_zrodlach}{ramka danych z kolumnami \code{baza}, \code{cel},
#'       \code{zrodlo}, \code{rekord}, \code{NF}, \code{NB}, \code{NR},
#'       \code{T}, \code{udzial_NF}, \code{udzial_NB}}
#'     \item{skladowe}{ramka danych z kolumnami \code{baza}, \code{cel},
#'       \code{n_zrodel}, \code{D}, \code{C}, \code{D_okreslone},
#'       \code{C_okreslone}, \code{zrodla_wylaczone}, \code{DI},
#'       \code{status}}
#'     \item{kompletnosc}{rekord celu, rok, liczba zrodel, zrodla bez
#'       rekordu w bazie, deklarowana liczba zrodel, prace cytujace bez
#'       roku}
#'     \item{parametry}{okno, konwencja poczatku okna, bazy i cele}
#'     \item{status}{ramka danych z kolumnami \code{baza}, \code{cel},
#'       \code{status}}
#'   }
#'
#' @examples
#' krawedzie <- data.frame(
#'   baza = "A",
#'   cytujacy = c("p", "p", "a", "b", "a", "c", "d"),
#'   cytowany = c("r1", "r2", "p", "p", "r1", "r1", "r2")
#' )
#' publikacje <- data.frame(
#'   baza = "A",
#'   id = c("p", "r1", "r2", "a", "b", "c", "d"),
#'   rok = c(2015, 2010, 2012, 2016, 2016, 2016, 2016)
#' )
#' siec <- przygotuj_cytowania(krawedzie, publikacje)
#' wynik <- oblicz_skladowe(siec, "p", okno = 5)
#' wynik$po_zrodlach
#' wynik$skladowe
#'
#' @export
oblicz_skladowe <- function(siec, cele, okno = 5,
                            poczatek_okna = c("rok_po_publikacji",
                                              "bez_ograniczenia"),
                            bazy = NULL) {
  poczatek_okna <- match.arg(poczatek_okna)
  oblicz_przelomowosc(siec, cele, okno, poczatek_okna, bazy,
                      z_zrodlami = TRUE)
}
