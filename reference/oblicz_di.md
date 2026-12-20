# Indeks przelomowosci liczony wzgledem sumy zrodel

Dla publikacji \\p\\ niech \\F\\ bedzie zbiorem prac cytujacych \\p\\ w
oknie cytowan, a \\B = \bigcup_i B_i\\ suma zbiorow prac cytujacych w
tym samym oknie poszczegolne zrodla \\p\\. Funkcja liczy \\N_i = \|F
\setminus B\|\\, \\N_j = \|F \cap B\|\\, \\N_k = \|B \setminus F\|\\
oraz \$\$DI = \frac{N_i - N_j}{N_i + N_j + N_k}.\$\$

## Usage

``` r
oblicz_di(
  siec,
  cele,
  okno = 5,
  poczatek_okna = c("rok_po_publikacji", "bez_ograniczenia"),
  bazy = NULL
)
```

## Arguments

- siec:

  Obiekt klasy `siec_cytowan` z
  [`przygotuj_cytowania`](https://samisamisamisami333.github.io/PrzelomoweR/reference/przygotuj_cytowania.md).

- cele:

  Wektor wspolnych identyfikatorow publikacji analizowanych.

- okno:

  Dlugosc okna cytowan w latach.

- poczatek_okna:

  Konwencja poczatku okna: `"rok_po_publikacji"` obejmuje prace cytujace
  z lat od `rok + 1` do `rok + okno`; `"bez_ograniczenia"` obejmuje
  prace z lat do `rok + okno` wlacznie, takze z roku publikacji i
  wczesniejsze, co odpowiada kodowi autorow zbioru CrossDI.

- bazy:

  Wektor nazw baz; `NULL` oznacza wszystkie bazy sieci.

## Value

Obiekt klasy `przelomowosc`. Skladnik `globalne` jest ramka danych z
kolumnami `baza`, `cel`, `id`, `rok`, `n_zrodel`, `Ni`, `Nj`, `Nk`,
`DI`, `udzial_i`, `udzial_j` i `status`. Skladniki `kompletnosc`,
`parametry` i `status` opisuja dane i wywolanie; `po_zrodlach`,
`skladowe` i `porownanie_baz` pozostaja puste.

## Details

Praca cytujaca kilka zrodel nalezy do \\B\\ jeden raz. Sama publikacja
\\p\\ nie nalezy do zadnego ze zbiorow. Prace cytujace bez roku nie
wchodza do okna i sa raportowane w tabeli kompletnosci.

## See also

[`oblicz_skladowe`](https://samisamisamisami333.github.io/PrzelomoweR/reference/oblicz_skladowe.md),
[`porownaj_bazy`](https://samisamisamisami333.github.io/PrzelomoweR/reference/porownaj_bazy.md)

## Examples

``` r
siec <- przygotuj_cytowania(bazy_przyklad$krawedzie,
                            bazy_przyklad$publikacje,
                            bazy_przyklad$dopasowanie)
wynik <- oblicz_di(siec, bazy_przyklad$cele, okno = 5)
head(wynik$globalne)
#>    baza cel  id  rok n_zrodel Ni Nj Nk         DI   udzial_i  udzial_j
#> 1 pelna c01 c01 2010        8  1 25 20 -0.5217391 0.02173913 0.5434783
#> 2 pelna c02 c02 2015        8  0  0 40  0.0000000 0.00000000 0.0000000
#> 3 pelna c03 c03 2014        8  1  5 31 -0.1081081 0.02702703 0.1351351
#> 4 pelna c04 c04 2011        0  5  0  0  1.0000000 1.00000000 0.0000000
#> 5 pelna c05 c05 2014        8  2  3 27 -0.0312500 0.06250000 0.0937500
#> 6 pelna c06 c06 2010        8 24  9 23  0.2678571 0.42857143 0.1607143
#>        status
#> 1          ok
#> 2          ok
#> 3          ok
#> 4 brak_zrodel
#> 5          ok
#> 6          ok
```
