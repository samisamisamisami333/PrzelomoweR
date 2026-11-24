#' Porownanie baz cytowan
#'
#' Funkcja zestawia wskazniki tych samych celow w kilku bazach i liczy
#' roznice wzgledem bazy odniesienia. Przy \code{wspolne_cele = TRUE}
#' porownanie obejmuje wylacznie cele ze statusem \code{"ok"} we wszystkich
#' bazach; pozostale cele trafiaja do tabeli wylaczen wraz ze statusem,
#' ktory spowodowal wylaczenie (np. brak rekordu celu, niepelna lista zrodel,
#' zerowy mianownik).
#'
#' @param wyniki Obiekt klasy \code{przelomowosc} z \code{\link{oblicz_di}}
#'   albo \code{\link{oblicz_skladowe}}, policzony dla co najmniej dwoch baz.
#' @param wspolne_cele Czy ograniczyc porownanie do celow poprawnie
#'   policzonych we wszystkich bazach.
#' @param odniesienie Nazwa bazy odniesienia; \code{NULL} oznacza pierwsza
#'   baze z \code{wyniki$parametry$bazy}.
#'
#' @return Obiekt \code{wyniki} z wypelnionym skladnikiem
#'   \code{porownanie_baz}: lista z tabela \code{tabela} (kolumny
#'   \code{cel}, \code{baza}, \code{DI}, \code{D}, \code{C},
#'   \code{n_zrodel}, \code{roznica_DI}, \code{roznica_D},
#'   \code{roznica_C}, \code{w_porownaniu}, \code{status}), tabela
#'   \code{wylaczone} oraz nazwa bazy \code{odniesienie}.
#'
#' @examples
#' siec <- przygotuj_cytowania(bazy_przyklad$krawedzie,
#'                             bazy_przyklad$publikacje,
#'                             bazy_przyklad$dopasowanie)
#' wynik <- oblicz_skladowe(siec, bazy_przyklad$cele)
#' wynik <- porownaj_bazy(wynik)
#' head(wynik$porownanie_baz$tabela)
#' wynik$porownanie_baz$wylaczone
#'
#' @export
porownaj_bazy <- function(wyniki, wspolne_cele = TRUE, odniesienie = NULL) {
  # TODO: kontrola argumentow (klasa wyniku, co najmniej dwie bazy,
  #   `odniesienie` wsrod baz wyniku, `wspolne_cele` jako TRUE/FALSE).
  if (!inherits(wyniki, "przelomowosc")) {
    stop("Argument `wyniki` musi byc obiektem klasy przelomowosc.",
         call. = FALSE)
  }
  bazy <- wyniki$parametry$bazy
  if (is.null(odniesienie)) odniesienie <- bazy[1]

  tabela <- wyniki$globalne[c("baza", "cel", "DI", "n_zrodel")]
  if (!is.null(wyniki$skladowe)) {
    tabela$D <- wyniki$skladowe$D
    tabela$C <- wyniki$skladowe$C
  } else {
    tabela$D <- NA_real_
    tabela$C <- NA_real_
  }
  tabela$status <- wyniki$status$status

  poprawne <- tapply(tabela$status == "ok", tabela$cel, all)
  tabela$w_porownaniu <- if (wspolne_cele) {
    as.logical(poprawne[tabela$cel])
  } else {
    tabela$status == "ok"
  }

  wzor <- tabela[tabela$baza == odniesienie, , drop = FALSE]
  pozycja <- match(tabela$cel, wzor$cel)
  tabela$roznica_DI <- tabela$DI - wzor$DI[pozycja]
  tabela$roznica_D <- tabela$D - wzor$D[pozycja]
  tabela$roznica_C <- tabela$C - wzor$C[pozycja]
  tabela <- tabela[c("cel", "baza", "DI", "D", "C", "n_zrodel",
                     "roznica_DI", "roznica_D", "roznica_C",
                     "w_porownaniu", "status")]
  tabela <- tabela[order(tabela$cel, match(tabela$baza, bazy)), ,
                   drop = FALSE]
  rownames(tabela) <- NULL

  wylaczone <- tabela[!tabela$w_porownaniu & tabela$status != "ok",
                      c("cel", "baza", "status")]
  rownames(wylaczone) <- NULL

  wyniki$porownanie_baz <- list(
    tabela = tabela,
    wylaczone = wylaczone,
    odniesienie = odniesienie,
    wspolne_cele = wspolne_cele
  )
  wyniki
}
