# Warstwa trzecia: dane, przy ktorych metoda nie ma sensu.
#
# Testy opisuja kontrakt bledow z briefu tematu. Oczekiwanym wynikiem jest
# zatrzymanie wykonania z komunikatem, a nie liczba. Walidacja wejscia nie
# jest jeszcze zaimplementowana, wiec testy sa pomijane; po implementacji
# kontroli w R/siec.R (przygotuj_cytowania), R/dopasowanie.R (znajdz_id)
# i R/di.R (oblicz_przelomowosc) nalezy usunac wywolania skip().
# Kontrola krawedzi do tej samej publikacji jest zaimplementowana
# i sprawdzana w test-siec.R.

pomin <- function() {
  skip("Walidacja wejscia do implementacji (kontrakt bledow, SPEC.md).")
}

test_that("niejednoznaczne dopasowanie celu zatrzymuje wykonanie", {
  pomin()
  krawedzie <- data.frame(baza = "A", cytujacy = "a", cytowany = "p")
  publikacje <- data.frame(baza = "A", id = c("p", "p2", "a"),
                           rok = c(2015, 2015, 2016))
  dopasowanie <- data.frame(cel = c("X", "X"), baza = c("A", "A"),
                            id = c("p", "p2"))
  expect_error(przygotuj_cytowania(krawedzie, publikacje, dopasowanie),
               "Brak jednoznacznego dopasowania publikacji miedzy bazami")
})

test_that("brak roku celu zatrzymuje obliczenia wymagajace okna", {
  pomin()
  krawedzie <- data.frame(baza = "A", cytujacy = "a", cytowany = "p")
  publikacje <- data.frame(baza = "A", id = c("p", "a"), rok = c(NA, 2016))
  siec <- przygotuj_cytowania(krawedzie, publikacje)
  expect_error(oblicz_di(siec, "p"),
               "Brak metadanych potrzebnych do wspolnego okna")
})

test_that("niepoprawne okno zatrzymuje wykonanie", {
  pomin()
  siec <- przygotuj_cytowania(bazy_przyklad$krawedzie,
                              bazy_przyklad$publikacje)
  komunikat <- "Okno musi byc dodatnia liczba calkowita"
  expect_error(oblicz_di(siec, "c01", okno = 0), komunikat)
  expect_error(oblicz_di(siec, "c01", okno = 2.5), komunikat)
  expect_error(oblicz_skladowe(siec, "c01", okno = -1), komunikat)
  expect_error(oblicz_di(siec, "c01", okno = NA), komunikat)
})

test_that("powtorzony identyfikator publikacji w bazie zatrzymuje wykonanie", {
  pomin()
  krawedzie <- data.frame(baza = "A", cytujacy = "a", cytowany = "p")
  publikacje <- data.frame(baza = "A", id = c("p", "p", "a"),
                           rok = c(2015, 2014, 2016))
  expect_error(przygotuj_cytowania(krawedzie, publikacje), "jednoznaczne")
})
