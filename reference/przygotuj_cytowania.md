# Przygotowanie sieci cytowan z kilku baz

Funkcja laczy tabele krawedzi i publikacji z oznaczeniem bazy, usuwa
powtorzone krawedzie z raportem ich liczby i buduje indeks potrzebny do
operacji na zbiorach: liste zrodel kazdej publikacji, liste prac
cytujacych kazda publikacje oraz rok kazdego rekordu.

## Usage

``` r
przygotuj_cytowania(krawedzie, publikacje, dopasowanie = NULL)
```

## Arguments

- krawedzie:

  Ramka danych z kolumnami `baza`, `cytujacy`, `cytowany`.

- publikacje:

  Ramka danych z kolumnami `baza`, `id`, `rok`. Opcjonalna kolumna
  `liczba_zrodel` podaje deklarowana dlugosc bibliografii; mniejsza
  liczba zrodel obecnych w sieci oznacza niepelna liste zrodel.

- dopasowanie:

  Ramka danych z kolumnami `cel`, `baza`, `id`, wiazaca wspolny
  identyfikator celu z identyfikatorem w kazdej bazie. Wartosc `NULL`
  oznacza, ze identyfikatory sa wspolne dla wszystkich baz.

## Value

Obiekt klasy `siec_cytowan`, lista ze skladnikami `krawedzie` (po
usunieciu duplikatow), `publikacje`, `dopasowanie`, `bazy`, `indeks`
(lista dla kazdej bazy) oraz `diagnostyka` (ramka danych z liczba
krawedzi, usunietych duplikatow i publikacji w kazdej bazie).

## Details

Krawedz jest skierowana od pracy cytujacej do cytowanej. Rok jest
potrzebny dla celow i prac cytujacych; zrodlo bez roku pozostaje w
sieci. Zrodlo nieobecne w tabeli publikacji danej bazy jest traktowane
jako brak rekordu, czyli brak informacji, a nie zrodlo bez cytowan.

## Examples

``` r
krawedzie <- data.frame(
  baza = "A",
  cytujacy = c("p", "p", "a", "b", "a", "c", "d", "a"),
  cytowany = c("r1", "r2", "p", "p", "r1", "r1", "r2", "p")
)
publikacje <- data.frame(
  baza = "A",
  id = c("p", "r1", "r2", "a", "b", "c", "d"),
  rok = c(2015, 2010, 2012, 2016, 2016, 2016, 2016)
)
siec <- przygotuj_cytowania(krawedzie, publikacje)
siec
#> Siec cytowan: 1 bazy
#> 
#>  baza krawedzie usuniete_duplikaty publikacje
#>     A         7                  1          7
#> 
#> Identyfikatory wspolne dla wszystkich baz.
```
