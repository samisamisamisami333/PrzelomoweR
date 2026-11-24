#' Przygotowanie sieci cytowan z kilku baz
#'
#' Funkcja laczy tabele krawedzi i publikacji z oznaczeniem bazy, usuwa
#' powtorzone krawedzie z raportem ich liczby i buduje indeks potrzebny do
#' operacji na zbiorach: liste zrodel kazdej publikacji, liste prac
#' cytujacych kazda publikacje oraz rok kazdego rekordu.
#'
#' Krawedz jest skierowana od pracy cytujacej do cytowanej. Rok jest
#' potrzebny dla celow i prac cytujacych; zrodlo bez roku pozostaje w sieci.
#' Zrodlo nieobecne w tabeli publikacji danej bazy jest traktowane jako brak
#' rekordu, czyli brak informacji, a nie zrodlo bez cytowan.
#'
#' @param krawedzie Ramka danych z kolumnami \code{baza}, \code{cytujacy},
#'   \code{cytowany}.
#' @param publikacje Ramka danych z kolumnami \code{baza}, \code{id},
#'   \code{rok}. Opcjonalna kolumna \code{liczba_zrodel} podaje deklarowana
#'   dlugosc bibliografii; mniejsza liczba zrodel obecnych w sieci oznacza
#'   niepelna liste zrodel.
#' @param dopasowanie Ramka danych z kolumnami \code{cel}, \code{baza},
#'   \code{id}, wiazaca wspolny identyfikator celu z identyfikatorem w kazdej
#'   bazie. Wartosc \code{NULL} oznacza, ze identyfikatory sa wspolne dla
#'   wszystkich baz.
#'
#' @return Obiekt klasy \code{siec_cytowan}, lista ze skladnikami
#'   \code{krawedzie} (po usunieciu duplikatow), \code{publikacje},
#'   \code{dopasowanie}, \code{bazy}, \code{indeks} (lista dla kazdej bazy)
#'   oraz \code{diagnostyka} (ramka danych z liczba krawedzi, usunietych
#'   duplikatow i publikacji w kazdej bazie).
#'
#' @examples
#' krawedzie <- data.frame(
#'   baza = "A",
#'   cytujacy = c("p", "p", "a", "b", "a", "c", "d", "a"),
#'   cytowany = c("r1", "r2", "p", "p", "r1", "r1", "r2", "p")
#' )
#' publikacje <- data.frame(
#'   baza = "A",
#'   id = c("p", "r1", "r2", "a", "b", "c", "d"),
#'   rok = c(2015, 2010, 2012, 2016, 2016, 2016, 2016)
#' )
#' siec <- przygotuj_cytowania(krawedzie, publikacje)
#' siec
#'
#' @export
przygotuj_cytowania <- function(krawedzie, publikacje, dopasowanie = NULL) {
  # TODO: kontrola wejscia zgodna z kontraktem bledow (SPEC.md):
  #   - typy kolumn i brak pustych identyfikatorow,
  #   - jednoznacznosc `id` wewnatrz bazy w `publikacje`,
  #   - jednoznacznosc par (cel, baza) w `dopasowanie`, komunikat
  #     "Brak jednoznacznego dopasowania publikacji miedzy bazami",
  #   - rok jako liczba calkowita; brak roku celu lub pracy cytujacej
  #     zatrzymuje obliczenia wymagajace okna, komunikat
  #     "Brak metadanych potrzebnych do wspolnego okna".
  #   Komunikaty bez znakow diakrytycznych, stop(..., call. = FALSE).
  #   Testy: tests/testthat/test-kontrakt-bledow.R (obecnie pomijane).
  sprawdz_kolumny(krawedzie, c("baza", "cytujacy", "cytowany"), "krawedzie")
  sprawdz_kolumny(publikacje, c("baza", "id", "rok"), "publikacje")

  krawedzie <- data.frame(
    baza = as.character(krawedzie$baza),
    cytujacy = as.character(krawedzie$cytujacy),
    cytowany = as.character(krawedzie$cytowany),
    stringsAsFactors = FALSE
  )
  if (any(krawedzie$cytujacy == krawedzie$cytowany)) {
    stop("Krawedz nie moze wskazywac tej samej publikacji.", call. = FALSE)
  }

  publikacje_robocze <- data.frame(
    baza = as.character(publikacje$baza),
    id = as.character(publikacje$id),
    rok = as.integer(publikacje$rok),
    stringsAsFactors = FALSE
  )
  if ("liczba_zrodel" %in% names(publikacje)) {
    publikacje_robocze$liczba_zrodel <- as.integer(publikacje$liczba_zrodel)
  }

  if (!is.null(dopasowanie)) {
    sprawdz_kolumny(dopasowanie, c("cel", "baza", "id"), "dopasowanie")
    dopasowanie <- data.frame(
      cel = as.character(dopasowanie$cel),
      baza = as.character(dopasowanie$baza),
      id = as.character(dopasowanie$id),
      stringsAsFactors = FALSE
    )
  }

  bazy <- unique(c(krawedzie$baza, publikacje_robocze$baza))
  duplikat <- duplicated(krawedzie)
  usuniete <- as.integer(table(factor(krawedzie$baza[duplikat], levels = bazy)))
  krawedzie <- krawedzie[!duplikat, , drop = FALSE]
  rownames(krawedzie) <- NULL

  indeks <- lapply(bazy, function(b) {
    k <- krawedzie[krawedzie$baza == b, , drop = FALSE]
    p <- publikacje_robocze[publikacje_robocze$baza == b, , drop = FALSE]
    list(
      zrodla = split(k$cytowany, k$cytujacy),
      cytujace = split(k$cytujacy, k$cytowany),
      rok = stats::setNames(p$rok, p$id),
      liczba_zrodel = if (is.null(p$liczba_zrodel)) NULL else
        stats::setNames(p$liczba_zrodel, p$id)
    )
  })
  names(indeks) <- bazy

  diagnostyka <- data.frame(
    baza = bazy,
    krawedzie = as.integer(table(factor(krawedzie$baza, levels = bazy))),
    usuniete_duplikaty = usuniete,
    publikacje = as.integer(table(factor(publikacje_robocze$baza,
                                         levels = bazy))),
    stringsAsFactors = FALSE
  )

  structure(
    list(
      krawedzie = krawedzie,
      publikacje = publikacje_robocze,
      dopasowanie = dopasowanie,
      bazy = bazy,
      indeks = indeks,
      diagnostyka = diagnostyka
    ),
    class = "siec_cytowan"
  )
}


sprawdz_kolumny <- function(tabela, wymagane, nazwa) {
  if (!is.data.frame(tabela)) {
    stop(sprintf("Argument `%s` musi byc ramka danych.", nazwa), call. = FALSE)
  }
  brakujace <- setdiff(wymagane, names(tabela))
  if (length(brakujace)) {
    stop(sprintf("Tabela `%s` nie zawiera kolumn: %s.", nazwa,
                 paste(brakujace, collapse = ", ")), call. = FALSE)
  }
  invisible(TRUE)
}
