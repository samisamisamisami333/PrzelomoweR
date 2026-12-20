test_that("metody wyniku dzialaja i zwracaja obiekty", {
  siec <- przygotuj_cytowania(bazy_przyklad$krawedzie,
                              bazy_przyklad$publikacje,
                              bazy_przyklad$dopasowanie)
  expect_output(print(siec), "Siec cytowan")
  w <- porownaj_bazy(oblicz_skladowe(siec, bazy_przyklad$cele))
  expect_output(print(w), "Porownanie baz")
  s <- summary(w)
  expect_s3_class(s, "summary.przelomowosc")
  expect_equal(nrow(s$bazy), 4)
  expect_output(print(s), "Statusy celow")
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)
  expect_s3_class(plot(w), "data.frame")
  expect_type(plot(w, typ = "bazy"), "list")
  expect_error(plot(oblicz_di(siec, bazy_przyklad$cele)), "oblicz_skladowe")
})
