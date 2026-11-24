# Male sieci do testow. Krawedz: cytujacy -> cytowany.

# Przyklad kontrolny z briefu: F = {a, b}, B_1 = {a, c}, B_2 = {d}.
# Cel p (2015) ma zrodla r1, r2; prace a, b, c, d pochodza z 2016 r.
siec_przykladowa <- function(dodatkowe_krawedzie = NULL,
                             dodatkowe_publikacje = NULL) {
  krawedzie <- data.frame(
    baza = "A",
    cytujacy = c("p", "p", "a", "b", "a", "c", "d"),
    cytowany = c("r1", "r2", "p", "p", "r1", "r1", "r2")
  )
  publikacje <- data.frame(
    baza = "A",
    id = c("p", "r1", "r2", "a", "b", "c", "d"),
    rok = c(2015, 2010, 2012, 2016, 2016, 2016, 2016)
  )
  krawedzie <- rbind(krawedzie, dodatkowe_krawedzie)
  publikacje <- rbind(publikacje, dodatkowe_publikacje)
  przygotuj_cytowania(krawedzie, publikacje)
}

# Losowa mala siec jednej bazy: cel, kilka zrodel, prace z lat -2..+6.
siec_losowa <- function(n_zrodel = 4, n_prac = 25) {
  zrodla <- paste0("r", seq_len(n_zrodel))
  prace <- paste0("w", seq_len(n_prac))
  lata <- 2015 + sample(-2:6, n_prac, replace = TRUE)
  cyt_cel <- stats::runif(n_prac) < 0.4 & lata >= 2015
  cyt_zr <- matrix(stats::runif(n_prac * n_zrodel) < 0.3, n_prac, n_zrodel)
  krawedzie <- data.frame(
    baza = "A",
    cytujacy = c(rep("p", n_zrodel), prace[cyt_cel],
                 prace[row(cyt_zr)[cyt_zr]]),
    cytowany = c(zrodla, rep("p", sum(cyt_cel)),
                 zrodla[col(cyt_zr)[cyt_zr]])
  )
  publikacje <- data.frame(
    baza = "A",
    id = c("p", zrodla, prace),
    rok = c(2015, rep(2005, n_zrodel), lata)
  )
  list(krawedzie = krawedzie, publikacje = publikacje)
}

# Niezalezna, najprostsza wersja obliczen: petla po pracach w oknie,
# wzorowana na kodzie autorow zbioru CrossDI.
referencja <- function(krawedzie, publikacje, cel, okno, poczatek) {
  rok <- publikacje$rok[publikacje$id == cel]
  zrodla <- krawedzie$cytowany[krawedzie$cytujacy == cel]
  lata <- stats::setNames(publikacje$rok, publikacje$id)
  w_oknie <- names(lata)[lata <= rok + okno &
                           (poczatek == "bez_ograniczenia" | lata >= rok + 1)]
  w_oknie <- setdiff(w_oknie, cel)
  ni <- nj <- nk <- 0
  for (w in w_oknie) {
    cytowane <- krawedzie$cytowany[krawedzie$cytujacy == w]
    cel_tak <- cel %in% cytowane
    zrodlo_tak <- any(zrodla %in% cytowane)
    if (cel_tak && !zrodlo_tak) ni <- ni + 1
    if (cel_tak && zrodlo_tak) nj <- nj + 1
    if (!cel_tak && zrodlo_tak) nk <- nk + 1
  }
  udzialy <- sapply(zrodla, function(z) {
    nf <- nb <- nr <- 0
    for (w in w_oknie) {
      cytowane <- krawedzie$cytowany[krawedzie$cytujacy == w]
      cel_tak <- cel %in% cytowane
      zrodlo_tak <- z %in% cytowane
      if (cel_tak && !zrodlo_tak) nf <- nf + 1
      if (cel_tak && zrodlo_tak) nb <- nb + 1
      if (!cel_tak && zrodlo_tak) nr <- nr + 1
    }
    tt <- nf + nb + nr
    c(nf = nf, nb = nb, nr = nr, t = tt)
  })
  list(Ni = ni, Nj = nj, Nk = nk,
       DI = if (ni + nj + nk > 0) (ni - nj) / (ni + nj + nk) else NA_real_,
       udzialy = udzialy)
}
