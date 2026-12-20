# Warstwa pierwsza: przypadki o wyniku policzonym recznie.

test_that("przyklad kontrolny odroznia DI od D i C", {
  # F = {a, b}, B_1 = {a, c}, B_2 = {d}, B = B_1 u B_2 = {a, c, d}
  # Globalnie: N_i = |F \ B| = |{b}| = 1, N_j = |F n B| = |{a}| = 1,
  #            N_k = |B \ F| = |{c, d}| = 2, DI = (1 - 1) / 4 = 0
  #            udzialy globalne N_i / 4 = 1/4 i N_j / 4 = 1/4
  # Zrodlo 1: NF = |{b}| = 1, NB = |{a}| = 1, NR = |{c}| = 1, T = 3
  # Zrodlo 2: NF = |{a, b}| = 2, NB = 0, NR = |{d}| = 1, T = 3
  # D = (1/3 + 2/3) / 2 = 1/2, C = (1/3 + 0) / 2 = 1/6, D - C = 1/3
  w <- oblicz_skladowe(siec_przykladowa(), "p", okno = 5)
  g <- w$globalne
  expect_equal(c(g$Ni, g$Nj, g$Nk), c(1, 1, 2))
  expect_equal(g$DI, 0)
  expect_equal(c(g$udzial_i, g$udzial_j), c(1 / 4, 1 / 4))
  z <- w$po_zrodlach
  expect_equal(z$zrodlo, c("r1", "r2"))
  expect_equal(z$NF, c(1, 2))
  expect_equal(z$NB, c(1, 0))
  expect_equal(z$NR, c(1, 1))
  expect_equal(z$T, c(3, 3))
  s <- w$skladowe
  expect_equal(s$D, 1 / 2)
  expect_equal(s$C, 1 / 6)
  expect_equal(s$D - s$C, 1 / 3)
  expect_identical(s$status, "ok")
})

test_that("praca cytujaca kilka zrodel liczy sie w B jeden raz", {
  # Praca e (2016) cytuje cel i oba zrodla: F = {a, b, e},
  # B = {a, c, d, e}; N_i = 1 (b), N_j = 2 (a, e), N_k = 2 (c, d)
  # DI = (1 - 2) / 5 = -1/5
  dodatkowe <- data.frame(baza = "A", cytujacy = c("e", "e", "e"),
                          cytowany = c("p", "r1", "r2"))
  siec <- siec_przykladowa(dodatkowe,
                           data.frame(baza = "A", id = "e", rok = 2016))
  g <- oblicz_di(siec, "p")$globalne
  expect_equal(c(g$Ni, g$Nj, g$Nk), c(1, 2, 2))
  expect_equal(g$DI, -1 / 5)
})

test_that("konwencja poczatku okna zmienia zbiory", {
  # Praca e (2015, rok publikacji celu) cytuje cel i zrodlo 1,
  # praca g (2013) cytuje zrodlo 2.
  # rok_po_publikacji: e i g poza oknem; wynik jak w przykladzie, DI = 0.
  # bez_ograniczenia: F = {a, b, e}, B = {a, c, d, e, g};
  #   N_i = 1, N_j = 2, N_k = 3, DI = (1 - 2) / 6 = -1/6.
  #   Zrodlo 1: B_1 = {a, c, e}: NF = 1, NB = 2, NR = 1, T = 4
  #   Zrodlo 2: B_2 = {d, g}:    NF = 3, NB = 0, NR = 2, T = 5
  #   D = (1/4 + 3/5) / 2 = 17/40, C = (2/4 + 0) / 2 = 1/4
  dodatkowe <- data.frame(baza = "A", cytujacy = c("e", "e", "g"),
                          cytowany = c("p", "r1", "r2"))
  siec <- siec_przykladowa(dodatkowe,
                           data.frame(baza = "A", id = c("e", "g"),
                                      rok = c(2015, 2013)))
  brief <- oblicz_skladowe(siec, "p", poczatek_okna = "rok_po_publikacji")
  expect_equal(brief$globalne$DI, 0)
  expect_equal(brief$skladowe$D, 1 / 2)
  autorzy <- oblicz_skladowe(siec, "p", poczatek_okna = "bez_ograniczenia")
  g <- autorzy$globalne
  expect_equal(c(g$Ni, g$Nj, g$Nk), c(1, 2, 3))
  expect_equal(g$DI, -1 / 6)
  expect_equal(autorzy$po_zrodlach$T, c(4, 5))
  expect_equal(autorzy$skladowe$D, 17 / 40)
  expect_equal(autorzy$skladowe$C, 1 / 4)
})

test_that("okno ogranicza prace cytujace od gory", {
  # Praca h (2021) cytuje cel: poza oknem 5 lat (2016-2020), w oknie 6 lat
  siec <- siec_przykladowa(
    data.frame(baza = "A", cytujacy = "h", cytowany = "p"),
    data.frame(baza = "A", id = "h", rok = 2021)
  )
  expect_equal(oblicz_di(siec, "p", okno = 5)$globalne$Ni, 1)
  expect_equal(oblicz_di(siec, "p", okno = 6)$globalne$Ni, 2)
})

test_that("zrodlo z T_i = 0 daje NA bez zmiany mianownika n", {
  # Cel q (2015) bez prac cytujacych; zrodlo s1 cytowane przez x (2016),
  # zrodlo s2 bez cytowan. F pusty: T_1 = |B_1| = 1, T_2 = 0.
  # D, C = NA (n = 2 zachowane); srednie po zrodlach okreslonych:
  # D_okreslone = 0 / 1 = 0, C_okreslone = 0, jedno zrodlo wylaczone.
  krawedzie <- data.frame(baza = "A", cytujacy = c("q", "q", "x"),
                          cytowany = c("s1", "s2", "s1"))
  publikacje <- data.frame(baza = "A", id = c("q", "s1", "s2", "x"),
                           rok = c(2015, 2010, 2010, 2016))
  w <- oblicz_skladowe(przygotuj_cytowania(krawedzie, publikacje), "q")
  s <- w$skladowe
  expect_true(is.na(s$D) && is.na(s$C))
  expect_equal(s$n_zrodel, 2)
  expect_equal(s$D_okreslone, 0)
  expect_equal(s$C_okreslone, 0)
  expect_equal(s$zrodla_wylaczone, 1)
  expect_identical(s$status, "zerowy_mianownik_zrodla")
  expect_true(is.na(w$po_zrodlach$udzial_NF[2]))
  # Globalnie: N_i = N_j = 0, N_k = 1, DI = 0
  expect_equal(w$globalne$DI, 0)
})

test_that("zrodlo bez cytowan przy niepustym F ma udzial NF rowny 1", {
  # Zrodlo r3 bez cytowan: B_3 pusty, NF_3 = |F| = 2, T_3 = 2
  siec <- siec_przykladowa(
    data.frame(baza = "A", cytujacy = "p", cytowany = "r3"),
    data.frame(baza = "A", id = "r3", rok = 2011)
  )
  w <- oblicz_skladowe(siec, "p")
  expect_equal(w$po_zrodlach$udzial_NF[3], 1)
  expect_equal(w$skladowe$D, (1 / 3 + 2 / 3 + 1) / 3)
})

test_that("brak zrodel i zerowy mianownik globalny", {
  # Cel bez zrodel: n = 0, D i C niezdefiniowane, status brak_zrodel;
  # wzor DI daje 1 przy niepustym F.
  krawedzie <- data.frame(baza = "A", cytujacy = "a", cytowany = "p")
  publikacje <- data.frame(baza = "A", id = c("p", "a"), rok = c(2015, 2016))
  w <- oblicz_skladowe(przygotuj_cytowania(krawedzie, publikacje), "p")
  expect_equal(w$globalne$DI, 1)
  expect_true(is.na(w$skladowe$D))
  expect_identical(w$skladowe$status, "brak_zrodel")
  expect_identical(w$globalne$status, "brak_zrodel")

  # Cel i zrodlo bez prac cytujacych w oknie: N_i + N_j + N_k = 0
  krawedzie <- data.frame(baza = "A", cytujacy = "p", cytowany = "r")
  publikacje <- data.frame(baza = "A", id = c("p", "r"), rok = c(2015, 2010))
  g <- oblicz_di(przygotuj_cytowania(krawedzie, publikacje), "p")$globalne
  expect_true(is.na(g$DI))
  expect_identical(g$status, "zerowy_mianownik")
})

test_that("brak rekordu zrodla rozni sie od zrodla bez cytowan", {
  # Zrodlo r9 jest w bibliografii celu, ale nie ma rekordu w bazie
  siec <- siec_przykladowa(
    data.frame(baza = "A", cytujacy = "p", cytowany = "r9")
  )
  w <- oblicz_skladowe(siec, "p")
  expect_identical(w$skladowe$status, "niepelne_zrodla")
  expect_equal(w$kompletnosc$zrodla_bez_rekordu, 1)
  expect_false(w$po_zrodlach$rekord[w$po_zrodlach$zrodlo == "r9"])
})
