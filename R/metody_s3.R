#' Metody dla wyniku przelomowosci
#'
#' Wypisanie, podsumowanie i wykres obiektu klasy \code{przelomowosc}.
#' Podsumowanie zestawia dla kazdej bazy liczbe celow, liczbe celow
#' poprawnie policzonych, srednie miary i rozklad statusow. Wykres
#' \code{"di_dc"} zestawia indeks globalny \eqn{DI} z roznica \eqn{D - C}
#' (punkty poza przekatna pokazuja, ze obie konstrukcje mierza co innego);
#' wykres \code{"bazy"} pokazuje rozklad \eqn{DI} w kazdej bazie.
#'
#' @param x,object Obiekt klasy \code{przelomowosc} albo
#'   \code{summary.przelomowosc}.
#' @param typ Rodzaj wykresu: \code{"di_dc"} albo \code{"bazy"}.
#' @param cyfry Liczba cyfr znaczacych w wydruku.
#' @param ... Argumenty przekazywane dalej; w \code{plot()} do funkcji
#'   graficznej.
#'
#' @return \code{print()} niewidocznie zwraca \code{x}. \code{summary()}
#'   zwraca obiekt klasy \code{summary.przelomowosc} z tabela \code{bazy}
#'   i tabela \code{statusy}. \code{plot()} niewidocznie zwraca dane
#'   wykresu.
#'
#' @examples
#' siec <- przygotuj_cytowania(bazy_przyklad$krawedzie,
#'                             bazy_przyklad$publikacje,
#'                             bazy_przyklad$dopasowanie)
#' wynik <- oblicz_skladowe(siec, bazy_przyklad$cele)
#' print(wynik)
#' summary(wynik)
#' plot(wynik)
#' plot(wynik, typ = "bazy")
#'
#' @name metody_przelomowosc
NULL

#' @rdname metody_przelomowosc
#' @export
print.przelomowosc <- function(x, cyfry = 3, ...) {
  p <- x$parametry
  cat("Wskazniki przelomowosci\n")
  cat(sprintf("  liczba celow: %d, liczba baz: %d, okno: %d lat (%s)\n\n",
              length(p$cele), length(p$bazy), as.integer(p$okno),
              p$poczatek_okna))
  tabela <- zestawienie_baz(x)
  liczbowe <- vapply(tabela, is.double, logical(1))
  tabela[liczbowe] <- lapply(tabela[liczbowe], signif, digits = cyfry)
  print(tabela, row.names = FALSE)
  if (!is.null(x$porownanie_baz)) {
    cat(sprintf("\nPorownanie baz wzgledem `%s`: %d celow w porownaniu, %d wylaczen\n",
                x$porownanie_baz$odniesienie,
                length(unique(x$porownanie_baz$tabela$cel[
                  x$porownanie_baz$tabela$w_porownaniu])),
                nrow(x$porownanie_baz$wylaczone)))
  }
  invisible(x)
}

#' @rdname metody_przelomowosc
#' @export
summary.przelomowosc <- function(object, ...) {
  statusy <- as.data.frame.matrix(table(object$status$baza,
                                        object$status$status))
  statusy <- cbind(baza = rownames(statusy), statusy)
  rownames(statusy) <- NULL
  structure(
    list(
      bazy = zestawienie_baz(object),
      statusy = statusy,
      kompletnosc = stats::aggregate(
        cbind(zrodla_bez_rekordu, cytujace_bez_roku) ~ baza,
        data = object$kompletnosc, FUN = function(v) sum(v, na.rm = TRUE),
        na.action = stats::na.pass
      ),
      parametry = object$parametry
    ),
    class = "summary.przelomowosc"
  )
}

#' @rdname metody_przelomowosc
#' @export
print.summary.przelomowosc <- function(x, cyfry = 3, ...) {
  cat(sprintf("Okno %d lat (%s)\n\n", as.integer(x$parametry$okno),
              x$parametry$poczatek_okna))
  tabela <- x$bazy
  liczbowe <- vapply(tabela, is.double, logical(1))
  tabela[liczbowe] <- lapply(tabela[liczbowe], signif, digits = cyfry)
  print(tabela, row.names = FALSE)
  cat("\nStatusy celow\n")
  print(x$statusy, row.names = FALSE)
  cat("\nKompletnosc danych (sumy po celach)\n")
  print(x$kompletnosc, row.names = FALSE)
  invisible(x)
}

#' @rdname metody_przelomowosc
#' @export
plot.przelomowosc <- function(x, typ = c("di_dc", "bazy"), ...) {
  typ <- match.arg(typ)
  bazy <- x$parametry$bazy
  kolory <- c("#2E5E9E", "#E0A030", "#5A9E4B", "#B5475B", "#7A6FB0")
  kolory <- rep(kolory, length.out = length(bazy))

  if (typ == "di_dc") {
    if (is.null(x$skladowe)) {
      stop("Wykres `di_dc` wymaga wyniku oblicz_skladowe().", call. = FALSE)
    }
    dane <- x$skladowe
    dane$roznica <- dane$D - dane$C
    dane <- dane[!is.na(dane$DI) & !is.na(dane$roznica), , drop = FALSE]
    graphics::plot(
      dane$DI, dane$roznica, xlim = c(-1, 1), ylim = c(-1, 1),
      pch = 19, col = kolory[match(dane$baza, bazy)], las = 1,
      xlab = "DI (wzgledem sumy zrodel)", ylab = "D - C (srednia po zrodlach)",
      main = "Indeks globalny a skladowe liczone po zrodlach", ...
    )
    graphics::abline(0, 1, lty = 2, col = "grey50")
    graphics::legend("topleft", legend = bazy, col = kolory, pch = 19,
                     bty = "n")
    return(invisible(dane))
  }

  dane <- x$globalne
  if (!is.null(x$porownanie_baz)) {
    tabela <- x$porownanie_baz$tabela
    w_porownaniu <- paste(tabela$baza, tabela$cel)[tabela$w_porownaniu]
    dane <- dane[paste(dane$baza, dane$cel) %in% w_porownaniu, , drop = FALSE]
  }
  dane$baza <- factor(dane$baza, levels = bazy)
  statystyki <- graphics::boxplot(
    DI ~ baza, data = dane, col = "#C9D6EA", border = "#2E5E9E", las = 1,
    ylim = c(-1, 1), xlab = "Baza", ylab = "DI",
    main = "Rozklad indeksu DI w bazach", ...
  )
  invisible(statystyki)
}


#' Wypisanie sieci cytowan
#'
#' @param x Obiekt klasy \code{siec_cytowan}.
#' @param ... Argumenty przekazywane dalej, obecnie nieuzywane.
#'
#' @return Niewidocznie zwraca \code{x}.
#'
#' @examples
#' siec <- przygotuj_cytowania(bazy_przyklad$krawedzie,
#'                             bazy_przyklad$publikacje)
#' siec
#'
#' @export
print.siec_cytowan <- function(x, ...) {
  cat(sprintf("Siec cytowan: %d bazy\n\n", length(x$bazy)))
  print(x$diagnostyka, row.names = FALSE)
  if (is.null(x$dopasowanie)) {
    cat("\nIdentyfikatory wspolne dla wszystkich baz.\n")
  } else {
    cat(sprintf("\nDopasowanie celow: %d wierszy.\n", nrow(x$dopasowanie)))
  }
  invisible(x)
}


zestawienie_baz <- function(x) {
  bazy <- x$parametry$bazy
  wiersze <- lapply(bazy, function(b) {
    g <- x$globalne[x$globalne$baza == b, , drop = FALSE]
    s <- x$status[x$status$baza == b, , drop = FALSE]
    wynik <- data.frame(
      baza = b,
      cele = nrow(g),
      ok = sum(s$status == "ok"),
      srednia_DI = mean(g$DI[s$status == "ok"]),
      stringsAsFactors = FALSE
    )
    if (!is.null(x$skladowe)) {
      k <- x$skladowe[x$skladowe$baza == b & x$skladowe$status == "ok", ,
                      drop = FALSE]
      wynik$srednia_D <- mean(k$D)
      wynik$srednia_C <- mean(k$C)
      wynik$srednia_D_minus_C <- mean(k$D - k$C)
    }
    wynik
  })
  do.call(rbind, wiersze)
}
