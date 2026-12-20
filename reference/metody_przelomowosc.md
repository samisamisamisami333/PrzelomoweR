# Metody dla wyniku przelomowosci

Wypisanie, podsumowanie i wykres obiektu klasy `przelomowosc`.
Podsumowanie zestawia dla kazdej bazy liczbe celow, liczbe celow
poprawnie policzonych, srednie miary i rozklad statusow. Wykres
`"di_dc"` zestawia indeks globalny \\DI\\ z roznica \\D - C\\ (punkty
poza przekatna pokazuja, ze obie konstrukcje mierza co innego); wykres
`"bazy"` pokazuje rozklad \\DI\\ w kazdej bazie.

## Usage

``` r
# S3 method for class 'przelomowosc'
print(x, cyfry = 3, ...)

# S3 method for class 'przelomowosc'
summary(object, ...)

# S3 method for class 'summary.przelomowosc'
print(x, cyfry = 3, ...)

# S3 method for class 'przelomowosc'
plot(x, typ = c("di_dc", "bazy"), ...)
```

## Arguments

- x, object:

  Obiekt klasy `przelomowosc` albo `summary.przelomowosc`.

- cyfry:

  Liczba cyfr znaczacych w wydruku.

- ...:

  Argumenty przekazywane dalej; w
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) do funkcji
  graficznej.

- typ:

  Rodzaj wykresu: `"di_dc"` albo `"bazy"`.

## Value

[`print()`](https://rdrr.io/r/base/print.html) niewidocznie zwraca `x`.
[`summary()`](https://rdrr.io/r/base/summary.html) zwraca obiekt klasy
`summary.przelomowosc` z tabela `bazy` i tabela `statusy`.
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) niewidocznie
zwraca dane wykresu.

## Examples

``` r
siec <- przygotuj_cytowania(bazy_przyklad$krawedzie,
                            bazy_przyklad$publikacje,
                            bazy_przyklad$dopasowanie)
wynik <- oblicz_skladowe(siec, bazy_przyklad$cele)
print(wynik)
#> Wskazniki przelomowosci
#>   liczba celow: 10, liczba baz: 4, okno: 5 lat (rok_po_publikacji)
#> 
#>        baza cele ok srednia_DI srednia_D srednia_C srednia_D_minus_C
#>       pelna   10  8   -0.00011     0.714    0.0549             0.659
#>      bez_10   10  7    0.06200     0.736    0.0396             0.696
#>      bez_30   10  7    0.18300     0.710    0.0270             0.683
#>  bez_zrodel   10  8    0.21000     0.754    0.0416             0.713
summary(wynik)
#> Okno 5 lat (rok_po_publikacji)
#> 
#>        baza cele ok srednia_DI srednia_D srednia_C srednia_D_minus_C
#>       pelna   10  8   -0.00011     0.714    0.0549             0.659
#>      bez_10   10  7    0.06200     0.736    0.0396             0.696
#>      bez_30   10  7    0.18300     0.710    0.0270             0.683
#>  bez_zrodel   10  8    0.21000     0.754    0.0416             0.713
#> 
#> Statusy celow
#>        baza brak_rekordu_celu brak_zrodel niepelne_zrodla ok
#>      bez_10                 1           1               0  7
#>      bez_30                 0           1               1  7
#>  bez_zrodel                 0           1               0  8
#>       pelna                 0           1               0  8
#>  zerowy_mianownik_zrodla
#>                        1
#>                        1
#>                        1
#>                        1
#> 
#> Kompletnosc danych (sumy po celach)
#>        baza zrodla_bez_rekordu cytujace_bez_roku
#>      bez_10                  0                 0
#>      bez_30                  1                 0
#>  bez_zrodel                  0                 0
#>       pelna                  0                 0
plot(wynik)

plot(wynik, typ = "bazy")

```
