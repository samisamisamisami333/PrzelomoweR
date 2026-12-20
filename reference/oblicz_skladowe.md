# Destabilizacja i konsolidacja liczone po zrodlach

Dla kazdego zrodla \\i = 1, \ldots, n\\ publikacji \\p\\ funkcja liczy
\\NF_i = \|F \setminus B_i\|\\, \\NB_i = \|F \cap B_i\|\\, \\NR_i =
\|B_i \setminus F\|\\ oraz \\T_i = NF_i + NB_i + NR_i\\, a nastepnie
srednie o rownych wagach zrodel: \$\$D =
\frac{1}{n}\sum\_{i=1}^{n}\frac{NF_i}{T_i}, \qquad C =
\frac{1}{n}\sum\_{i=1}^{n}\frac{NB_i}{T_i}.\$\$

## Usage

``` r
oblicz_skladowe(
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

Obiekt klasy `przelomowosc` ze skladnikami:

- globalne:

  tabela indeksu globalnego, jak w
  [`oblicz_di`](https://samisamisamisami333.github.io/PrzelomoweR/reference/oblicz_di.md)

- po_zrodlach:

  ramka danych z kolumnami `baza`, `cel`, `zrodlo`, `rekord`, `NF`,
  `NB`, `NR`, `T`, `udzial_NF`, `udzial_NB`

- skladowe:

  ramka danych z kolumnami `baza`, `cel`, `n_zrodel`, `D`, `C`,
  `D_okreslone`, `C_okreslone`, `zrodla_wylaczone`, `DI`, `status`

- kompletnosc:

  rekord celu, rok, liczba zrodel, zrodla bez rekordu w bazie,
  deklarowana liczba zrodel, prace cytujace bez roku

- parametry:

  okno, konwencja poczatku okna, bazy i cele

- status:

  ramka danych z kolumnami `baza`, `cel`, `status`

## Details

\\D\\ jest srednim udzialem prac cytujacych publikacje bez danego
zrodla, a \\C\\ srednim udzialem prac cytujacych publikacje razem ze
zrodlem. Roznica \\D - C\\ nie jest w ogolnosci rowna indeksowi
globalnemu \\DI\\: dla \\F = \\a, b\\\\, \\B_1 = \\a, c\\\\, \\B_2 =
\\d\\\\ jest \\DI = 0\\, a \\D - C = 1/3\\.

Zrodlo z \\T_i = 0\\ (brak prac cytujacych publikacje i brak prac
cytujacych zrodlo w oknie) ma udzialy niezdefiniowane. Podstawowe \\D\\
i \\C\\ sa wtedy `NA`, bez zmiany mianownika \\n\\. Kolumny
`D_okreslone` i `C_okreslone` podaja srednie po zrodlach z \\T_i \> 0\\,
czyli konwencje kodu autorow zbioru CrossDI, a kolumna
`zrodla_wylaczone` liczbe pominietych zrodel.

## Examples

``` r
krawedzie <- data.frame(
  baza = "A",
  cytujacy = c("p", "p", "a", "b", "a", "c", "d"),
  cytowany = c("r1", "r2", "p", "p", "r1", "r1", "r2")
)
publikacje <- data.frame(
  baza = "A",
  id = c("p", "r1", "r2", "a", "b", "c", "d"),
  rok = c(2015, 2010, 2012, 2016, 2016, 2016, 2016)
)
siec <- przygotuj_cytowania(krawedzie, publikacje)
wynik <- oblicz_skladowe(siec, "p", okno = 5)
wynik$po_zrodlach
#>   baza cel zrodlo rekord NF NB NR T udzial_NF udzial_NB
#> 1    A   p     r1   TRUE  1  1  1 3 0.3333333 0.3333333
#> 2    A   p     r2   TRUE  2  0  1 3 0.6666667 0.0000000
wynik$skladowe
#>   baza cel n_zrodel   D         C D_okreslone C_okreslone zrodla_wylaczone DI
#> 1    A   p        2 0.5 0.1666667         0.5   0.1666667                0  0
#>   status
#> 1     ok
```
