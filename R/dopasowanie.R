# Dopasowanie wspolnego identyfikatora celu do identyfikatora w bazie.
#
# Bez tabeli dopasowania identyfikator celu jest wspolny dla wszystkich baz
# i wymaga rekordu w tabeli publikacji danej bazy. Z tabela dopasowania
# identyfikator pochodzi z wiersza (cel, baza). Brak wiersza albo brak
# rekordu oznacza brak celu w bazie (status "brak_rekordu_celu").
znajdz_id <- function(siec, cele, baza) {
  rekordy <- names(siec$indeks[[baza]]$rok)
  if (is.null(siec$dopasowanie)) {
    id <- cele
  } else {
    d <- siec$dopasowanie[siec$dopasowanie$baza == baza, , drop = FALSE]
    # TODO: niejednoznaczne dopasowanie (kilka wierszy dla jednej pary
    #   cel-baza) wymaga zatrzymania z komunikatem kontraktu; obecnie
    #   uzywany jest pierwszy wiersz.
    id <- d$id[match(cele, d$cel)]
  }
  id[!id %in% rekordy] <- NA_character_
  id
}
