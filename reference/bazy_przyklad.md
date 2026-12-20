# Przykladowa siec cytowan w czterech bazach

Siec o znanej strukturze dla 10 celow, po 8 zrodel i 100 prac
pozniejszych na cel, w czterech umownych bazach o roznym pokryciu. Zbior
wygenerowany funkcja
[`generuj_bazy`](https://samisamisamisami333.github.io/PrzelomoweR/reference/generuj_bazy.md)
w skrypcie `data-raw/generuj_dane.R`.

## Usage

``` r
bazy_przyklad
```

## Format

Lista z elementami:

- krawedzie:

  ramka danych z kolumnami `baza`, `cytujacy`, `cytowany`

- publikacje:

  ramka danych z kolumnami `baza`, `id`, `rok`

- dopasowanie:

  ramka danych z kolumnami `cel`, `baza`, `id`

- cele:

  wektor identyfikatorow celow

- prawda:

  licznosci i miary pelnej sieci dla obu konwencji poczatku okna (okno 5
  lat)

- usuniete:

  krawedzie usuniete w bazach o ograniczonym pokryciu

- parametry:

  argumenty generatora i wylosowane parametry celow

## Source

Dane symulowane, `data-raw/generuj_dane.R`.

## Examples

``` r
table(bazy_przyklad$krawedzie$baza)
#> 
#>     bez_10     bez_30 bez_zrodel      pelna 
#>        688        535        579        768 
head(bazy_przyklad$prawda)
#>   cel     poczatek_okna n_zrodel Ni Nj Nk          DI         D          C
#> 1 c01 rok_po_publikacji        8  1 25 20 -0.52173913 0.7032740 0.18876843
#> 2 c01  bez_ograniczenia        8  3 29 25 -0.45614035 0.7053022 0.18704610
#> 3 c02 rok_po_publikacji        8  0  0 40  0.00000000        NA         NA
#> 4 c02  bez_ograniczenia        8  0  0 50  0.00000000        NA         NA
#> 5 c03 rok_po_publikacji        8  1  5 31 -0.10810811 0.6156003 0.06439394
#> 6 c03  bez_ograniczenia        8  3  6 40 -0.06122449 0.6427422 0.05890805
#>   D_okreslone C_okreslone
#> 1   0.7032740  0.18876843
#> 2   0.7053022  0.18704610
#> 3   0.0000000  0.00000000
#> 4   0.0000000  0.00000000
#> 5   0.6156003  0.06439394
#> 6   0.6427422  0.05890805
```
