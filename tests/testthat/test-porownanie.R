test_that("porownanie obejmuje wspolne cele poprawne we wszystkich bazach", {
  siec <- przygotuj_cytowania(bazy_przyklad$krawedzie,
                              bazy_przyklad$publikacje,
                              bazy_przyklad$dopasowanie)
  w <- porownaj_bazy(oblicz_skladowe(siec, bazy_przyklad$cele))
  p <- w$porownanie_baz
  expect_identical(p$odniesienie, "pelna")
  # c02 (zerowy mianownik zrodla), c03 (niepelne zrodla w bez_30),
  # c04 (brak zrodel), c05 (brak rekordu celu w bez_10)
  wylaczone_cele <- unique(p$tabela$cel[!p$tabela$w_porownaniu])
  expect_setequal(wylaczone_cele, c("c02", "c03", "c04", "c05"))
  expect_true(all(p$wylaczone$status != "ok"))
  odniesienie <- p$tabela[p$tabela$baza == "pelna", ]
  expect_true(all(odniesienie$roznica_DI == 0, na.rm = TRUE))
  # Kazdy cel w porownaniu wystepuje we wszystkich czterech bazach
  w_porownaniu <- p$tabela[p$tabela$w_porownaniu, ]
  expect_true(all(table(w_porownaniu$cel) == 4))
})

test_that("bez wymogu wspolnych celow porownanie obejmuje kazdy cel ok", {
  siec <- przygotuj_cytowania(bazy_przyklad$krawedzie,
                              bazy_przyklad$publikacje,
                              bazy_przyklad$dopasowanie)
  w <- porownaj_bazy(oblicz_di(siec, bazy_przyklad$cele),
                     wspolne_cele = FALSE, odniesienie = "bez_30")
  t <- w$porownanie_baz$tabela
  expect_identical(t$w_porownaniu, t$status == "ok")
  expect_true(all(is.na(t$D)))
  expect_identical(w$porownanie_baz$odniesienie, "bez_30")
})
