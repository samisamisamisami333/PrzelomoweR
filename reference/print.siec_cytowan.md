# Wypisanie sieci cytowan

Wypisanie sieci cytowan

## Usage

``` r
# S3 method for class 'siec_cytowan'
print(x, ...)
```

## Arguments

- x:

  Obiekt klasy `siec_cytowan`.

- ...:

  Argumenty przekazywane dalej, obecnie nieuzywane.

## Value

Niewidocznie zwraca `x`.

## Examples

``` r
siec <- przygotuj_cytowania(bazy_przyklad$krawedzie,
                            bazy_przyklad$publikacje)
siec
#> Siec cytowan: 4 bazy
#> 
#>        baza krawedzie usuniete_duplikaty publikacje
#>       pelna       768                  0       1082
#>      bez_10       688                  0       1081
#>      bez_30       535                  0       1081
#>  bez_zrodel       579                  0       1082
#> 
#> Identyfikatory wspolne dla wszystkich baz.
```
