test_that("powtorzone krawedzie sa usuwane z raportem liczby", {
  krawedzie <- data.frame(
    baza = c("A", "A", "A", "B", "B"),
    cytujacy = c("a", "a", "b", "a", "a"),
    cytowany = c("p", "p", "p", "p", "p")
  )
  publikacje <- data.frame(baza = rep(c("A", "B"), each = 3),
                           id = rep(c("p", "a", "b"), 2),
                           rok = rep(c(2015, 2016, 2016), 2))
  siec <- przygotuj_cytowania(krawedzie, publikacje)
  expect_equal(siec$diagnostyka$usuniete_duplikaty, c(1L, 1L))
  expect_equal(siec$diagnostyka$krawedzie, c(2L, 1L))
  expect_equal(siec$bazy, c("A", "B"))
})

test_that("krawedz do tej samej publikacji zatrzymuje wykonanie", {
  krawedzie <- data.frame(baza = "A", cytujacy = c("a", "p"),
                          cytowany = c("p", "p"))
  publikacje <- data.frame(baza = "A", id = c("p", "a"), rok = c(2015, 2016))
  expect_error(przygotuj_cytowania(krawedzie, publikacje),
               "Krawedz nie moze wskazywac tej samej publikacji")
})

test_that("brak wymaganej kolumny zatrzymuje wykonanie", {
  expect_error(przygotuj_cytowania(data.frame(baza = "A", cytujacy = "a"),
                                   data.frame(baza = "A", id = "a", rok = 1)),
               "cytowany")
})

test_that("dopasowanie wiaze rozne identyfikatory celu w bazach", {
  # Ten sam cel ma identyfikator "p" w bazie A i "P-1" w bazie B
  krawedzie <- data.frame(
    baza = c("A", "A", "B", "B"),
    cytujacy = c("p", "a", "P-1", "a"),
    cytowany = c("r", "p", "r", "P-1")
  )
  publikacje <- data.frame(
    baza = c("A", "A", "A", "B", "B", "B"),
    id = c("p", "r", "a", "P-1", "r", "a"),
    rok = c(2015, 2010, 2016, 2015, 2010, 2016)
  )
  dopasowanie <- data.frame(cel = c("X", "X"), baza = c("A", "B"),
                            id = c("p", "P-1"))
  siec <- przygotuj_cytowania(krawedzie, publikacje, dopasowanie)
  g <- oblicz_di(siec, "X")$globalne
  expect_equal(g$id, c("p", "P-1"))
  expect_equal(g$DI, c(1, 1))

  # Cel bez wiersza dopasowania w bazie B ma status brak_rekordu_celu
  siec2 <- przygotuj_cytowania(krawedzie, publikacje, dopasowanie[1, ])
  g2 <- oblicz_di(siec2, "X")$globalne
  expect_identical(g2$status, c("ok", "brak_rekordu_celu"))
  expect_true(is.na(g2$DI[2]))
})
