# Procedura generowania danych: pelna siec jest prawda konstrukcyjna,
# a bazy o ograniczonym pokryciu powstaja przez kontrolowane usuniecia.

dane_testowe <- generuj_bazy(liczba_celow = 12, liczba_przyszlych = 120)
siec_testowa <- przygotuj_cytowania(dane_testowe$krawedzie,
                                    dane_testowe$publikacje,
                                    dane_testowe$dopasowanie)

test_that("generator jest powtarzalny i nie zmienia stanu generatora", {
  set.seed(1)
  przed <- .Random.seed
  a <- generuj_bazy(liczba_celow = 6, liczba_przyszlych = 40)
  expect_identical(.Random.seed, przed)
  b <- generuj_bazy(liczba_celow = 6, liczba_przyszlych = 40)
  expect_identical(a, b)
})

test_that("pakiet odtwarza prawde konstrukcyjna pelnej sieci", {
  for (poczatek in c("rok_po_publikacji", "bez_ograniczenia")) {
    w <- oblicz_skladowe(siec_testowa, dane_testowe$cele, okno = 5,
                         poczatek_okna = poczatek, bazy = "pelna")
    p <- dane_testowe$prawda[dane_testowe$prawda$poczatek_okna == poczatek, ]
    expect_equal(w$globalne$Ni, p$Ni)
    expect_equal(w$globalne$Nj, p$Nj)
    expect_equal(w$globalne$Nk, p$Nk)
    expect_equal(w$globalne$DI, p$DI)
    expect_equal(w$skladowe$D, p$D)
    expect_equal(w$skladowe$C, p$C)
    expect_equal(w$skladowe$D_okreslone, p$D_okreslone)
    expect_equal(w$skladowe$C_okreslone, p$C_okreslone)
  }
})

test_that("przypadki brzegowe maja wlasciwe statusy", {
  w <- oblicz_skladowe(siec_testowa, dane_testowe$cele)
  status <- function(cel, baza) {
    w$status$status[w$status$cel == cel & w$status$baza == baza]
  }
  expect_identical(status("c02", "pelna"), "zerowy_mianownik_zrodla")
  expect_identical(status("c03", "bez_30"), "niepelne_zrodla")
  expect_identical(status("c03", "pelna"), "ok")
  expect_identical(status("c04", "pelna"), "brak_zrodel")
  expect_identical(status("c05", "bez_10"), "brak_rekordu_celu")
  zrodla_c01 <- w$po_zrodlach[w$po_zrodlach$baza == "pelna" &
                                w$po_zrodlach$cel == "c01", ]
  expect_equal(zrodla_c01$NB[8] + zrodla_c01$NR[8], 0)
})

test_that("usuniete krawedzie sa zapisane i odpowiadaja ubytkowi", {
  k <- dane_testowe$krawedzie
  pelna <- k[k$baza == "pelna", c("cytujacy", "cytowany")]
  for (b in c("bez_10", "bez_30", "bez_zrodel")) {
    zostale <- k[k$baza == b, c("cytujacy", "cytowany")]
    usuniete <- dane_testowe$usuniete[dane_testowe$usuniete$baza == b,
                                      c("cytujacy", "cytowany")]
    expect_equal(nrow(zostale) + nrow(usuniete), nrow(pelna))
    polaczone <- rbind(zostale, usuniete)
    expect_setequal(paste(polaczone$cytujacy, polaczone$cytowany),
                    paste(pelna$cytujacy, pelna$cytowany))
  }
  udzial <- function(b) mean(dane_testowe$usuniete$baza == b) *
    nrow(dane_testowe$usuniete) / nrow(pelna)
  expect_equal(udzial("bez_10"), 0.10, tolerance = 0.3)
  expect_equal(udzial("bez_30"), 0.30, tolerance = 0.15)
})

test_that("cele roznia sie miedzy soba", {
  w <- oblicz_skladowe(siec_testowa, dane_testowe$cele, bazy = "pelna")
  ok <- w$skladowe$status == "ok"
  expect_gt(stats::sd(w$globalne$DI[ok]), 0.05)
  expect_gt(stats::sd((w$skladowe$D - w$skladowe$C)[ok]), 0.05)
})
