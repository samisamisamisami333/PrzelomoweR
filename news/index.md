# Changelog

## PrzelomoweR 0.0.1

- Przygotowanie sieci cytowań z kilku baz z usuwaniem powtórzonych
  krawędzi i dopasowaniem celów
  ([`przygotuj_cytowania()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/przygotuj_cytowania.md)).
- Indeks przełomowości liczony względem sumy źródeł
  ([`oblicz_di()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/oblicz_di.md))
  oraz miary destabilizacji i konsolidacji liczone po źródłach
  ([`oblicz_skladowe()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/oblicz_skladowe.md)),
  z dwiema konwencjami początku okna cytowań.
- Raport zerowych mianowników, brakujących rekordów i kompletności
  danych; średnie po źródłach określonych w konwencji kodu autorów
  zbioru CrossDI.
- Porównanie baz na wspólnym zbiorze celów
  ([`porownaj_bazy()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/porownaj_bazy.md)).
- Procedura generowania sieci o znanej strukturze w czterech bazach o
  różnym pokryciu
  ([`generuj_bazy()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/generuj_bazy.md))
  i zbiór przykładowy `bazy_przyklad`.
- Metody [`print()`](https://rdrr.io/r/base/print.html),
  [`summary()`](https://rdrr.io/r/base/summary.html) i
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) klasy
  `przelomowosc`.
