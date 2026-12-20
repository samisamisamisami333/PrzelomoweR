#' Indeks przelomowosci liczony wzgledem sumy zrodel
#'
#' Dla publikacji \eqn{p} niech \eqn{F} bedzie zbiorem prac cytujacych
#' \eqn{p} w oknie cytowan, a \eqn{B = \bigcup_i B_i} suma zbiorow prac
#' cytujacych w tym samym oknie poszczegolne zrodla \eqn{p}. Funkcja liczy
#' \eqn{N_i = |F \setminus B|}, \eqn{N_j = |F \cap B|},
#' \eqn{N_k = |B \setminus F|} oraz
#' \deqn{DI = \frac{N_i - N_j}{N_i + N_j + N_k}.}
#'
#' Praca cytujaca kilka zrodel nalezy do \eqn{B} jeden raz. Sama publikacja
#' \eqn{p} nie nalezy do zadnego ze zbiorow. Prace cytujace bez roku nie
#' wchodza do okna i sa raportowane w tabeli kompletnosci.
#'
#' @param siec Obiekt klasy \code{siec_cytowan} z
#'   \code{\link{przygotuj_cytowania}}.
#' @param cele Wektor wspolnych identyfikatorow publikacji analizowanych.
#' @param okno Dlugosc okna cytowan w latach.
#' @param poczatek_okna Konwencja poczatku okna:
#'   \code{"rok_po_publikacji"} obejmuje prace cytujace z lat od
#'   \code{rok + 1} do \code{rok + okno}; \code{"bez_ograniczenia"} obejmuje
#'   prace z lat do \code{rok + okno} wlacznie, takze z roku publikacji
#'   i wczesniejsze, co odpowiada kodowi autorow zbioru CrossDI.
#' @param bazy Wektor nazw baz; \code{NULL} oznacza wszystkie bazy sieci.
#'
#' @return Obiekt klasy \code{przelomowosc}. Skladnik \code{globalne} jest
#'   ramka danych z kolumnami \code{baza}, \code{cel}, \code{id}, \code{rok},
#'   \code{n_zrodel}, \code{Ni}, \code{Nj}, \code{Nk}, \code{DI},
#'   \code{udzial_i}, \code{udzial_j} i \code{status}. Skladniki
#'   \code{kompletnosc}, \code{parametry} i \code{status} opisuja dane
#'   i wywolanie; \code{po_zrodlach}, \code{skladowe} i \code{porownanie_baz}
#'   pozostaja puste.
#'
#' @seealso \code{\link{oblicz_skladowe}}, \code{\link{porownaj_bazy}}
#'
#' @examples
#' siec <- przygotuj_cytowania(bazy_przyklad$krawedzie,
#'                             bazy_przyklad$publikacje,
#'                             bazy_przyklad$dopasowanie)
#' wynik <- oblicz_di(siec, bazy_przyklad$cele, okno = 5)
#' head(wynik$globalne)
#'
#' @export
oblicz_di <- function(siec, cele, okno = 5,
                      poczatek_okna = c("rok_po_publikacji",
                                        "bez_ograniczenia"),
                      bazy = NULL) {
  poczatek_okna <- match.arg(poczatek_okna)
  oblicz_przelomowosc(siec, cele, okno, poczatek_okna, bazy,
                      z_zrodlami = FALSE)
}


# Zbiory F i B_i jednej publikacji w jednej bazie.
zbiory_celu <- function(indeks, id, okno, poczatek_okna) {
  rok <- unname(indeks$rok[id])
  w_oknie <- function(cytujace) {
    cytujace <- unique(cytujace)
    cytujace <- cytujace[cytujace != id]
    lata <- unname(indeks$rok[cytujace])
    znane <- !is.na(lata)
    dozwolone <- znane & lata <= rok + okno
    if (poczatek_okna == "rok_po_publikacji") {
      dozwolone <- dozwolone & lata >= rok + 1
    }
    list(prace = cytujace[dozwolone], bez_roku = cytujace[!znane])
  }
  zrodla <- unique(as.character(indeks$zrodla[[id]]))
  f <- w_oknie(indeks$cytujace[[id]])
  b <- lapply(zrodla, function(a) w_oknie(indeks$cytujace[[a]]))
  list(
    rok = rok,
    zrodla = zrodla,
    rekord_zrodla = zrodla %in% names(indeks$rok),
    deklarowane = if (is.null(indeks$liczba_zrodel)) NA_integer_ else
      unname(indeks$liczba_zrodel[id]),
    F = f$prace,
    B = lapply(b, `[[`, "prace"),
    bez_roku = unique(c(f$bez_roku, unlist(lapply(b, `[[`, "bez_roku"))))
  )
}


# Wspolny silnik obliczen dla oblicz_di() i oblicz_skladowe().
oblicz_przelomowosc <- function(siec, cele, okno, poczatek_okna, bazy,
                                z_zrodlami) {
  # TODO: kontrola argumentow: `siec` klasy siec_cytowan; `cele` jako
  #   niepusty wektor znakowy bez powtorzen; `okno` jako dodatnia liczba
  #   calkowita, komunikat "Okno musi byc dodatnia liczba calkowita";
  #   `bazy` jako podzbior siec$bazy.
  if (!inherits(siec, "siec_cytowan")) {
    stop("Argument `siec` musi byc wynikiem przygotuj_cytowania().",
         call. = FALSE)
  }
  if (is.null(bazy)) bazy <- siec$bazy
  cele <- as.character(cele)

  globalne <- list()
  po_zrodlach <- list()
  skladowe <- list()
  kompletnosc <- list()

  for (b in bazy) {
    indeks <- siec$indeks[[b]]
    identyfikatory <- znajdz_id(siec, cele, b)
    for (j in seq_along(cele)) {
      w <- wynik_celu(indeks, identyfikatory[j], okno, poczatek_okna)
      klucz <- data.frame(baza = b, cel = cele[j], stringsAsFactors = FALSE)
      globalne[[length(globalne) + 1L]] <- cbind(klucz, w$globalne)
      kompletnosc[[length(kompletnosc) + 1L]] <- cbind(klucz, w$kompletnosc)
      if (z_zrodlami) {
        skladowe[[length(skladowe) + 1L]] <- cbind(klucz, w$skladowe)
        if (nrow(w$po_zrodlach)) {
          po_zrodlach[[length(po_zrodlach) + 1L]] <-
            cbind(klucz[rep(1L, nrow(w$po_zrodlach)), ], w$po_zrodlach)
        }
      }
    }
  }

  globalne <- polacz(globalne)
  kompletnosc <- polacz(kompletnosc)
  if (z_zrodlami) {
    skladowe <- polacz(skladowe)
    po_zrodlach <- if (length(po_zrodlach)) polacz(po_zrodlach) else
      pusta_tabela_zrodel()
    status <- skladowe[c("baza", "cel", "status")]
  } else {
    skladowe <- NULL
    po_zrodlach <- NULL
    status <- globalne[c("baza", "cel", "status")]
  }

  structure(
    list(
      globalne = globalne,
      po_zrodlach = po_zrodlach,
      skladowe = skladowe,
      porownanie_baz = NULL,
      kompletnosc = kompletnosc,
      parametry = list(okno = okno, poczatek_okna = poczatek_okna,
                       bazy = bazy, cele = cele),
      status = status
    ),
    class = "przelomowosc"
  )
}


# Wszystkie licznosci i miary jednej publikacji w jednej bazie.
wynik_celu <- function(indeks, id, okno, poczatek_okna) {
  if (is.na(id)) {
    return(wynik_pusty(id, NA_integer_, "brak_rekordu_celu"))
  }
  rok <- unname(indeks$rok[id])
  if (is.na(rok)) {
    return(wynik_pusty(id, rok, "brak_roku_celu"))
  }

  z <- zbiory_celu(indeks, id, okno, poczatek_okna)
  n <- length(z$zrodla)
  suma_b <- unique(unlist(z$B))
  ni <- sum(!z$F %in% suma_b)
  nj <- length(z$F) - ni
  nk <- sum(!suma_b %in% z$F)
  mianownik <- ni + nj + nk
  di <- if (mianownik > 0) (ni - nj) / mianownik else NA_real_

  nf <- vapply(z$B, function(bi) sum(!z$F %in% bi), numeric(1))
  nb <- length(z$F) - nf
  nr <- vapply(z$B, function(bi) sum(!bi %in% z$F), numeric(1))
  t <- nf + nb + nr
  udzial_nf <- ifelse(t > 0, nf / t, NA_real_)
  udzial_nb <- ifelse(t > 0, nb / t, NA_real_)

  bez_rekordu <- sum(!z$rekord_zrodla)
  niepelne <- bez_rekordu > 0 ||
    (!is.na(z$deklarowane) && z$deklarowane > n)

  status_wspolny <- if (n == 0) "brak_zrodel" else if (niepelne)
    "niepelne_zrodla" else "ok"
  status_globalny <- if (status_wspolny == "ok" && is.na(di))
    "zerowy_mianownik" else status_wspolny
  status_skladowych <- if (status_wspolny == "ok" && any(t == 0))
    "zerowy_mianownik_zrodla" else status_wspolny

  okreslone <- t > 0
  list(
    globalne = data.frame(
      id = id, rok = rok, n_zrodel = n, Ni = ni, Nj = nj, Nk = nk, DI = di,
      udzial_i = if (mianownik > 0) ni / mianownik else NA_real_,
      udzial_j = if (mianownik > 0) nj / mianownik else NA_real_,
      status = status_globalny, stringsAsFactors = FALSE
    ),
    po_zrodlach = data.frame(
      zrodlo = z$zrodla, rekord = z$rekord_zrodla,
      NF = nf, NB = nb, NR = nr, T = t,
      udzial_NF = udzial_nf, udzial_NB = udzial_nb,
      stringsAsFactors = FALSE
    ),
    skladowe = data.frame(
      n_zrodel = n,
      D = if (n > 0 && all(okreslone)) mean(udzial_nf) else NA_real_,
      C = if (n > 0 && all(okreslone)) mean(udzial_nb) else NA_real_,
      D_okreslone = if (any(okreslone)) mean(udzial_nf[okreslone]) else
        NA_real_,
      C_okreslone = if (any(okreslone)) mean(udzial_nb[okreslone]) else
        NA_real_,
      zrodla_wylaczone = sum(!okreslone),
      DI = di,
      status = status_skladowych, stringsAsFactors = FALSE
    ),
    kompletnosc = data.frame(
      rekord_celu = TRUE, rok_celu = rok, n_zrodel = n,
      zrodla_bez_rekordu = bez_rekordu,
      deklarowana_liczba_zrodel = z$deklarowane,
      cytujace_bez_roku = length(z$bez_roku),
      stringsAsFactors = FALSE
    )
  )
}


wynik_pusty <- function(id, rok, status) {
  list(
    globalne = data.frame(
      id = id, rok = rok, n_zrodel = NA_integer_, Ni = NA_real_,
      Nj = NA_real_, Nk = NA_real_, DI = NA_real_, udzial_i = NA_real_,
      udzial_j = NA_real_, status = status, stringsAsFactors = FALSE
    ),
    po_zrodlach = pusta_tabela_zrodel(),
    skladowe = data.frame(
      n_zrodel = NA_integer_, D = NA_real_, C = NA_real_,
      D_okreslone = NA_real_, C_okreslone = NA_real_,
      zrodla_wylaczone = NA_integer_, DI = NA_real_, status = status,
      stringsAsFactors = FALSE
    ),
    kompletnosc = data.frame(
      rekord_celu = !is.na(id), rok_celu = rok, n_zrodel = NA_integer_,
      zrodla_bez_rekordu = NA_integer_, deklarowana_liczba_zrodel = NA_integer_,
      cytujace_bez_roku = NA_integer_, stringsAsFactors = FALSE
    )
  )
}


pusta_tabela_zrodel <- function() {
  data.frame(zrodlo = character(0), rekord = logical(0), NF = numeric(0),
             NB = numeric(0), NR = numeric(0), T = numeric(0),
             udzial_NF = numeric(0), udzial_NB = numeric(0),
             stringsAsFactors = FALSE)
}


polacz <- function(lista) {
  wynik <- do.call(rbind, lista)
  rownames(wynik) <- NULL
  wynik
}
