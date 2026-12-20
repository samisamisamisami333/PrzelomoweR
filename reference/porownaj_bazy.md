# Porownanie baz cytowan

Funkcja zestawia wskazniki tych samych celow w kilku bazach i liczy
roznice wzgledem bazy odniesienia. Przy `wspolne_cele = TRUE` porownanie
obejmuje wylacznie cele ze statusem `"ok"` we wszystkich bazach;
pozostale cele trafiaja do tabeli wylaczen wraz ze statusem, ktory
spowodowal wylaczenie (np. brak rekordu celu, niepelna lista zrodel,
zerowy mianownik).

## Usage

``` r
porownaj_bazy(wyniki, wspolne_cele = TRUE, odniesienie = NULL)
```

## Arguments

- wyniki:

  Obiekt klasy `przelomowosc` z
  [`oblicz_di`](https://samisamisamisami333.github.io/PrzelomoweR/reference/oblicz_di.md)
  albo
  [`oblicz_skladowe`](https://samisamisamisami333.github.io/PrzelomoweR/reference/oblicz_skladowe.md),
  policzony dla co najmniej dwoch baz.

- wspolne_cele:

  Czy ograniczyc porownanie do celow poprawnie policzonych we wszystkich
  bazach.

- odniesienie:

  Nazwa bazy odniesienia; `NULL` oznacza pierwsza baze z
  `wyniki$parametry$bazy`.

## Value

Obiekt `wyniki` z wypelnionym skladnikiem `porownanie_baz`: lista z
tabela `tabela` (kolumny `cel`, `baza`, `DI`, `D`, `C`, `n_zrodel`,
`roznica_DI`, `roznica_D`, `roznica_C`, `w_porownaniu`, `status`),
tabela `wylaczone` oraz nazwa bazy `odniesienie`.

## Examples

``` r
siec <- przygotuj_cytowania(bazy_przyklad$krawedzie,
                            bazy_przyklad$publikacje,
                            bazy_przyklad$dopasowanie)
wynik <- oblicz_skladowe(siec, bazy_przyklad$cele)
wynik <- porownaj_bazy(wynik)
head(wynik$porownanie_baz$tabela)
#>   cel       baza          DI         D          C n_zrodel roznica_DI
#> 1 c01      pelna -0.52173913 0.7032740 0.18876843        8  0.0000000
#> 2 c01     bez_10 -0.37777778 0.6974892 0.14592001        7  0.1439614
#> 3 c01     bez_30  0.02941176 0.7429924 0.12803030        4  0.5511509
#> 4 c01 bez_zrodel  0.46153846 0.8814103 0.09294872        3  0.9832776
#> 5 c02      pelna  0.00000000        NA         NA        8  0.0000000
#> 6 c02     bez_10  0.00000000        NA         NA        7  0.0000000
#>      roznica_D   roznica_C w_porownaniu                  status
#> 1  0.000000000  0.00000000         TRUE                      ok
#> 2 -0.005784752 -0.04284842         TRUE                      ok
#> 3  0.039718435 -0.06073813         TRUE                      ok
#> 4  0.178136267 -0.09581972         TRUE                      ok
#> 5           NA          NA        FALSE zerowy_mianownik_zrodla
#> 6           NA          NA        FALSE zerowy_mianownik_zrodla
wynik$porownanie_baz$wylaczone
#>    cel       baza                  status
#> 1  c02      pelna zerowy_mianownik_zrodla
#> 2  c02     bez_10 zerowy_mianownik_zrodla
#> 3  c02     bez_30 zerowy_mianownik_zrodla
#> 4  c02 bez_zrodel zerowy_mianownik_zrodla
#> 5  c03     bez_30         niepelne_zrodla
#> 6  c04      pelna             brak_zrodel
#> 7  c04     bez_10             brak_zrodel
#> 8  c04     bez_30             brak_zrodel
#> 9  c04 bez_zrodel             brak_zrodel
#> 10 c05     bez_10       brak_rekordu_celu
```
