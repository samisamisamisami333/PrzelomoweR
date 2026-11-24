# Warstwa druga: wlasnosci niezalezne od danych i zgodnosc z niezalezna
# implementacja (petla po pracach w oknie).

test_that("wynik zgadza sie z niezalezna implementacja", {
  withr::local_seed(14)
  for (powtorzenie in 1:30) {
    s <- siec_losowa(n_zrodel = sample(1:5, 1), n_prac = sample(5:30, 1))
    siec <- przygotuj_cytowania(s$krawedzie, s$publikacje)
    for (poczatek in c("rok_po_publikacji", "bez_ograniczenia")) {
      okno <- sample(2:5, 1)
      w <- oblicz_skladowe(siec, "p", okno = okno, poczatek_okna = poczatek)
      ref <- referencja(siec$krawedzie, siec$publikacje, "p", okno, poczatek)
      expect_equal(c(w$globalne$Ni, w$globalne$Nj, w$globalne$Nk),
                   c(ref$Ni, ref$Nj, ref$Nk))
      expect_equal(w$globalne$DI, ref$DI)
      expect_equal(w$po_zrodlach$NF, unname(ref$udzialy["nf", ]))
      expect_equal(w$po_zrodlach$NB, unname(ref$udzialy["nb", ]))
      expect_equal(w$po_zrodlach$NR, unname(ref$udzialy["nr", ]))
    }
  }
})

test_that("miary mieszcza sie w swoich zakresach", {
  withr::local_seed(15)
  for (powtorzenie in 1:40) {
    s <- siec_losowa(n_zrodel = sample(1:6, 1), n_prac = sample(3:40, 1))
    w <- oblicz_skladowe(przygotuj_cytowania(s$krawedzie, s$publikacje), "p")
    g <- w$globalne
    k <- w$skladowe
    z <- w$po_zrodlach
    if (!is.na(g$DI)) expect_true(g$DI >= -1 && g$DI <= 1)
    if (!is.na(k$D)) {
      expect_true(k$D >= 0 && k$D <= 1 && k$C >= 0 && k$C <= 1)
      expect_lte(k$D + k$C, 1 + 1e-12)
    }
    # N_i + N_j = |F| = NF_i + NB_i dla kazdego zrodla
    expect_true(all(z$NF + z$NB == g$Ni + g$Nj))
    expect_true(all(c(g$Ni, g$Nj, g$Nk, z$NF, z$NB, z$NR) >= 0))
  }
})

test_that("kolejnosc krawedzi i zrodel nie zmienia wyniku", {
  withr::local_seed(16)
  s <- siec_losowa(n_zrodel = 5, n_prac = 30)
  a <- oblicz_skladowe(przygotuj_cytowania(s$krawedzie, s$publikacje), "p")
  przetasowane <- s$krawedzie[sample(nrow(s$krawedzie)), ]
  b <- oblicz_skladowe(przygotuj_cytowania(przetasowane, s$publikacje), "p")
  expect_equal(a$globalne$DI, b$globalne$DI)
  expect_equal(a$skladowe$D, b$skladowe$D)
  expect_equal(a$skladowe$C, b$skladowe$C)
  expect_equal(a$po_zrodlach[order(a$po_zrodlach$zrodlo), "NF"],
               b$po_zrodlach[order(b$po_zrodlach$zrodlo), "NF"])
})

test_that("roznica D - C nie musi byc rowna DI", {
  w <- oblicz_skladowe(siec_przykladowa(), "p")
  expect_false(isTRUE(all.equal(w$skladowe$D - w$skladowe$C,
                                w$globalne$DI)))
})
