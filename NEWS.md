# PrzelomoweR 0.0.1

* Przygotowanie sieci cytowań z kilku baz z usuwaniem powtórzonych krawędzi
  i dopasowaniem celów (`przygotuj_cytowania()`).
* Indeks przełomowości liczony względem sumy źródeł (`oblicz_di()`) oraz
  miary destabilizacji i konsolidacji liczone po źródłach
  (`oblicz_skladowe()`), z dwiema konwencjami początku okna cytowań.
* Raport zerowych mianowników, brakujących rekordów i kompletności danych;
  średnie po źródłach określonych w konwencji kodu autorów zbioru CrossDI.
* Porównanie baz na wspólnym zbiorze celów (`porownaj_bazy()`).
* Procedura generowania sieci o znanej strukturze w czterech bazach
  o różnym pokryciu (`generuj_bazy()`) i zbiór przykładowy `bazy_przyklad`.
* Metody `print()`, `summary()` i `plot()` klasy `przelomowosc`.
