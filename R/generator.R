#' Generowanie sieci cytowan o znanej strukturze i jej wersji w kilku bazach
#'
#' Procedura tworzy publikacje analizowane (cele), ich zrodla oraz prace
#' pozniejsze, ktore cytuja cel, jego zrodla albo jedno i drugie. Pelna siec
#' stanowi prawde konstrukcyjna: licznosci \eqn{N_i, N_j, N_k}, \eqn{NF_i,
#' NB_i, NR_i} oraz miary \eqn{DI}, \eqn{D}, \eqn{C} sa wyznaczane wprost
#' z macierzy losowania, niezaleznie od funkcji obliczeniowych pakietu.
#' Z pelnej sieci powstaja trzy umowne bazy o ograniczonym pokryciu.
#'
#' Dla celu \eqn{t} z rokiem \eqn{y_t \sim U\{2010, \ldots, 2015\}}:
#' \itemize{
#'   \item sklonnosc do cytowania celu \eqn{\pi_t \sim Beta(1, 6)},
#'   \item sklonnosc do wspolcytowania \eqn{\kappa_t \sim Beta(1, 2)},
#'   \item popularnosc zrodla \eqn{i = 1, \ldots, n}:
#'     \eqn{z_i = 2.4^2 / (1.4 + i)^2} (rozklad typu Zipfa, \eqn{z_1 = 1}),
#'   \item kazda z \code{liczba_przyszlych} prac ma przesuniecie roku
#'     \eqn{\delta \in \{-3, \ldots, 7\}} z prawdopodobienstwem
#'     proporcjonalnym do \eqn{\exp(-(\delta - 2)^2 / 8)},
#'   \item praca z \eqn{\delta \ge 0} cytuje cel z prawdopodobienstwem
#'     \eqn{\pi_t}; praca z \eqn{\delta < 0} nie cytuje celu,
#'   \item praca cytujaca cel cytuje zrodlo \eqn{i} z prawdopodobienstwem
#'     \eqn{\min(1, \kappa_t z_i)}, pozostale prace z prawdopodobienstwem
#'     \eqn{0.25 z_i},
#'   \item rok zrodla \eqn{y_t - U\{4, \ldots, 12\}}, wczesniejszy od
#'     wszystkich prac pozniejszych.
#' }
#'
#' Przypadki brzegowe wbudowane w konstrukcje: cel 1 ma zrodlo bez cytowan
#' (ostatnie zrodlo), cel 2 nie ma prac cytujacych i ma zrodlo bez cytowan
#' (\eqn{T_i = 0}), rekord pierwszego zrodla
#' celu 3 jest nieobecny w bazie \code{bez_30}, cel 4 nie ma zrodel, cel 5
#' jest nieobecny w bazie \code{bez_10}. Bazy: \code{pelna} (cala siec),
#' \code{bez_10} i \code{bez_30} (losowe usuniecie 10\% i 30\% krawedzi),
#' \code{bez_zrodel} (usuniecie 30\% krawedzi wskazujacych zrodla i 5\%
#' pozostalych). Kolejnosc losowania z ziarnem \code{ziarno}: parametry
#' celow, nastepnie cele po kolei (lata prac, cytowania celu, cytowania
#' zrodel, lata zrodel). Usuniecia krawedzi sa losowane z ziarnem
#' \code{ziarno + 1} dla kolejnych baz.
#'
#' @param ziarno Ziarno generatora liczb losowych. Stan generatora w sesji
#'   uzytkownika zostaje przywrocony po zakonczeniu losowania.
#' @param liczba_celow Liczba publikacji analizowanych, co najmniej 5.
#' @param liczba_zrodel Liczba zrodel kazdego celu (poza celem 4).
#' @param liczba_przyszlych Liczba prac pozniejszych losowanych dla kazdego
#'   celu.
#' @param okno Okno cytowan, dla ktorego liczona jest prawda konstrukcyjna.
#'
#' @return Lista ze skladnikami:
#'   \describe{
#'     \item{krawedzie}{ramka danych \code{baza}, \code{cytujacy},
#'       \code{cytowany} dla wszystkich baz}
#'     \item{publikacje}{ramka danych \code{baza}, \code{id}, \code{rok}}
#'     \item{dopasowanie}{ramka danych \code{cel}, \code{baza}, \code{id}}
#'     \item{cele}{wektor identyfikatorow celow}
#'     \item{prawda}{ramka danych z licznosciami i miarami pelnej sieci dla
#'       obu konwencji poczatku okna}
#'     \item{usuniete}{ramka danych krawedzi usunietych w kazdej bazie}
#'     \item{parametry}{lista argumentow wywolania}
#'   }
#'
#' @examples
#' dane <- generuj_bazy(liczba_celow = 6, liczba_przyszlych = 50)
#' table(dane$krawedzie$baza)
#' head(dane$prawda)
#'
#' @export
generuj_bazy <- function(ziarno = 202714, liczba_celow = 30,
                         liczba_zrodel = 8, liczba_przyszlych = 300,
                         okno = 5) {
  # TODO: kontrola argumentow (dodatnie liczby calkowite,
  #   liczba_celow >= 5 dla przypadkow brzegowych).
  cele <- sprintf("c%02d", seq_len(liczba_celow))
  przesuniecia <- -3:7
  wagi_lat <- exp(-(przesuniecia - 2)^2 / 8)
  popularnosc <- (1.4 + 1)^2 / (1.4 + seq_len(liczba_zrodel))^2
  bazy <- c("pelna", "bez_10", "bez_30", "bez_zrodel")

  losowanie <- withr::with_seed(ziarno, {
    lata_celow <- sample(2010:2015, liczba_celow, replace = TRUE)
    pi_t <- stats::rbeta(liczba_celow, 1, 6)
    kappa_t <- stats::rbeta(liczba_celow, 1, 2)
    celowe <- lapply(seq_len(liczba_celow), function(t) {
      delta <- sample(przesuniecia, liczba_przyszlych, replace = TRUE,
                      prob = wagi_lat)
      cyt_cel <- delta >= 0 & stats::runif(liczba_przyszlych) < pi_t[t]
      p_z_celem <- pmin(1, kappa_t[t] * popularnosc)
      p_bez_celu <- 0.25 * popularnosc
      progi <- outer(cyt_cel, seq_len(liczba_zrodel), function(c, i) {
        ifelse(c, p_z_celem[i], p_bez_celu[i])
      })
      cyt_zr <- matrix(stats::runif(liczba_przyszlych * liczba_zrodel),
                       liczba_przyszlych, liczba_zrodel) < progi
      lata_zrodel <- lata_celow[t] - sample(4:12, liczba_zrodel,
                                            replace = TRUE)
      list(delta = delta, cyt_cel = cyt_cel, cyt_zr = cyt_zr,
           lata_zrodel = lata_zrodel)
    })
    list(lata_celow = lata_celow, pi_t = pi_t, kappa_t = kappa_t,
         celowe = celowe)
  })

  # Przypadki brzegowe nakladane po losowaniu, bez zmiany kolejnosci losowan
  celowe <- losowanie$celowe
  celowe[[1]]$cyt_zr[, liczba_zrodel] <- FALSE
  celowe[[2]]$cyt_cel[] <- FALSE
  celowe[[2]]$cyt_zr[, liczba_zrodel] <- FALSE
  celowe[[4]]$cyt_zr <- celowe[[4]]$cyt_zr[, 0, drop = FALSE]
  celowe[[4]]$lata_zrodel <- integer(0)

  krawedzie <- list()
  publikacje <- list()
  prawda <- list()
  for (t in seq_len(liczba_celow)) {
    g <- celowe[[t]]
    rok <- losowanie$lata_celow[t]
    zrodla <- if (ncol(g$cyt_zr)) sprintf("%s_z%d", cele[t],
                                          seq_len(ncol(g$cyt_zr))) else
      character(0)
    prace <- sprintf("%s_p%03d", cele[t], seq_len(liczba_przyszlych))

    krawedzie[[t]] <- data.frame(
      cytujacy = c(rep(cele[t], length(zrodla)),
                   prace[g$cyt_cel],
                   prace[row(g$cyt_zr)[g$cyt_zr]]),
      cytowany = c(zrodla,
                   rep(cele[t], sum(g$cyt_cel)),
                   zrodla[col(g$cyt_zr)[g$cyt_zr]]),
      stringsAsFactors = FALSE
    )
    publikacje[[t]] <- data.frame(
      id = c(cele[t], zrodla, prace),
      rok = as.integer(c(rok, g$lata_zrodel, rok + g$delta)),
      stringsAsFactors = FALSE
    )
    prawda[[t]] <- rbind(
      prawda_celu(cele[t], g, okno, "rok_po_publikacji"),
      prawda_celu(cele[t], g, okno, "bez_ograniczenia")
    )
  }
  krawedzie <- do.call(rbind, krawedzie)
  publikacje <- do.call(rbind, publikacje)
  prawda <- do.call(rbind, prawda)
  rownames(prawda) <- NULL

  do_zrodla <- grepl("_z[0-9]+$", krawedzie$cytowany)
  usuwanie <- withr::with_seed(ziarno + 1L, {
    list(
      bez_10 = stats::runif(nrow(krawedzie)) < 0.10,
      bez_30 = stats::runif(nrow(krawedzie)) < 0.30,
      bez_zrodel = stats::runif(nrow(krawedzie)) <
        ifelse(do_zrodla, 0.30, 0.05)
    )
  })

  wszystkie_krawedzie <- list(cbind(baza = "pelna", krawedzie))
  wszystkie_publikacje <- list(cbind(baza = "pelna", publikacje))
  usuniete <- list()
  for (b in bazy[-1]) {
    usun <- usuwanie[[b]]
    wszystkie_krawedzie[[b]] <- cbind(baza = b, krawedzie[!usun, ])
    usuniete[[b]] <- cbind(baza = b, krawedzie[usun, ])
    rekordy <- publikacje
    if (b == "bez_30") rekordy <- rekordy[rekordy$id != "c03_z1", ]
    if (b == "bez_10") rekordy <- rekordy[rekordy$id != "c05", ]
    wszystkie_publikacje[[b]] <- cbind(baza = b, rekordy)
  }
  krawedzie_baz <- do.call(rbind, wszystkie_krawedzie)
  publikacje_baz <- do.call(rbind, wszystkie_publikacje)
  usuniete <- do.call(rbind, usuniete)
  rownames(krawedzie_baz) <- NULL
  rownames(publikacje_baz) <- NULL
  rownames(usuniete) <- NULL

  dopasowanie <- expand.grid(cel = cele, baza = bazy,
                             stringsAsFactors = FALSE)
  dopasowanie <- dopasowanie[!(dopasowanie$cel == "c05" &
                                 dopasowanie$baza == "bez_10"), ]
  dopasowanie$id <- dopasowanie$cel
  rownames(dopasowanie) <- NULL

  list(
    krawedzie = krawedzie_baz,
    publikacje = publikacje_baz,
    dopasowanie = dopasowanie,
    cele = cele,
    prawda = prawda,
    usuniete = usuniete,
    parametry = list(ziarno = ziarno, liczba_celow = liczba_celow,
                     liczba_zrodel = liczba_zrodel,
                     liczba_przyszlych = liczba_przyszlych, okno = okno,
                     pi_t = losowanie$pi_t, kappa_t = losowanie$kappa_t,
                     lata_celow = losowanie$lata_celow)
  )
}


# Prawda konstrukcyjna jednego celu, wprost z macierzy losowania.
prawda_celu <- function(cel, g, okno, poczatek_okna) {
  w_oknie <- g$delta <= okno
  if (poczatek_okna == "rok_po_publikacji") w_oknie <- w_oknie & g$delta >= 1
  f <- g$cyt_cel & w_oknie
  b <- g$cyt_zr & w_oknie
  dowolne <- if (ncol(b)) rowSums(b) > 0 else rep(FALSE, length(f))
  ni <- sum(f & !dowolne)
  nj <- sum(f & dowolne)
  nk <- sum(!f & dowolne)
  nf <- colSums(f & !b)
  nb <- colSums(f & b)
  nr <- colSums(!f & b)
  t <- nf + nb + nr
  n <- ncol(b)
  okreslone <- t > 0
  data.frame(
    cel = cel, poczatek_okna = poczatek_okna, n_zrodel = n,
    Ni = ni, Nj = nj, Nk = nk,
    DI = if (ni + nj + nk > 0) (ni - nj) / (ni + nj + nk) else NA_real_,
    D = if (n > 0 && all(okreslone)) mean(nf / t) else NA_real_,
    C = if (n > 0 && all(okreslone)) mean(nb / t) else NA_real_,
    D_okreslone = if (any(okreslone)) mean((nf / t)[okreslone]) else NA_real_,
    C_okreslone = if (any(okreslone)) mean((nb / t)[okreslone]) else NA_real_,
    stringsAsFactors = FALSE
  )
}
