# Wskaźniki przełomowości w kilku bazach

Poradnik prowadzi przez pełną ścieżkę analizy na danych syntetycznych:
od tabel krawędzi i publikacji, przez indeks globalny i składowe liczone
po źródłach, po porównanie baz o różnym pokryciu i wpływ konwencji okna
cytowań.

``` r

library(PrzelomoweR)
```

## Dane o znanej strukturze

Funkcja
[`generuj_bazy()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/generuj_bazy.md)
tworzy sieć cytowań dla celów, ich źródeł i prac późniejszych oraz trzy
bazy o ograniczonym pokryciu. Tabela `prawda` zawiera liczności i miary
pełnej sieci policzone wprost z konstrukcji.

``` r

dane <- generuj_bazy(liczba_celow = 12, liczba_przyszlych = 150)
table(dane$krawedzie$baza)
#> 
#>     bez_10     bez_30 bez_zrodel      pelna 
#>       1131        888        942       1254
head(dane$prawda)
#>   cel     poczatek_okna n_zrodel Ni Nj Nk          DI         D          C
#> 1 c01 rok_po_publikacji        8  1  4 47 -0.05769231 0.4775408 0.08101457
#> 2 c01  bez_ograniczenia        8  1  5 65 -0.05633803 0.4662363 0.06683156
#> 3 c02 rok_po_publikacji        8  0  0 56  0.00000000        NA         NA
#> 4 c02  bez_ograniczenia        8  0  0 72  0.00000000        NA         NA
#> 5 c03 rok_po_publikacji        8  7  3 43  0.07547170 0.6427779 0.02626488
#> 6 c03  bez_ograniczenia        8  9  3 60  0.08333333 0.6213634 0.02097701
#>   D_okreslone C_okreslone
#> 1   0.4775408  0.08101457
#> 2   0.4662363  0.06683156
#> 3   0.0000000  0.00000000
#> 4   0.0000000  0.00000000
#> 5   0.6427779  0.02626488
#> 6   0.6213634  0.02097701
```

## Sieć cytowań

Funkcja
[`przygotuj_cytowania()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/przygotuj_cytowania.md)
łączy tabele z kilku baz, usuwa powtórzone krawędzie i buduje indeks
zbiorów.

``` r

siec <- przygotuj_cytowania(dane$krawedzie, dane$publikacje,
                            dane$dopasowanie)
siec
#> Siec cytowan: 4 bazy
#> 
#>        baza krawedzie usuniete_duplikaty publikacje
#>       pelna      1254                  0       1900
#>      bez_10      1131                  0       1899
#>      bez_30       888                  0       1899
#>  bez_zrodel       942                  0       1900
#> 
#> Dopasowanie celow: 47 wierszy.
```

## Indeks globalny i składowe

Funkcja
[`oblicz_skladowe()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/oblicz_skladowe.md)
zwraca indeks globalny, liczności dla każdego źródła oraz miary $`D`$ i
$`C`$. Wynik dla pełnej sieci odtwarza prawdę konstrukcyjną.

``` r

wynik <- oblicz_skladowe(siec, dane$cele, okno = 5)
pelna <- wynik$skladowe[wynik$skladowe$baza == "pelna", ]
prawda <- dane$prawda[dane$prawda$poczatek_okna == "rok_po_publikacji", ]
all.equal(pelna$D, prawda$D)
#> [1] TRUE
head(wynik$po_zrodlach)
#>    baza cel zrodlo rekord NF NB NR  T udzial_NF  udzial_NB
#> 1 pelna c01 c01_z1   TRUE  3  2 21 26 0.1153846 0.07692308
#> 2 pelna c01 c01_z2   TRUE  3  2 12 17 0.1764706 0.11764706
#> 3 pelna c01 c01_z3   TRUE  4  1  6 11 0.3636364 0.09090909
#> 4 pelna c01 c01_z4   TRUE  4  1  8 13 0.3076923 0.07692308
#> 5 pelna c01 c01_z5   TRUE  4  1  2  7 0.5714286 0.14285714
#> 6 pelna c01 c01_z6   TRUE  4  1  2  7 0.5714286 0.14285714
```

Punkty poza przekątną pokazują, że różnica $`D - C`$ i indeks $`DI`$
mierzą co innego.

``` r

plot(wynik)
```

![](poradnik_files/figure-html/unnamed-chunk-6-1.png)

## Porównanie baz

Funkcja
[`porownaj_bazy()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/porownaj_bazy.md)
ogranicza porównanie do celów poprawnie policzonych we wszystkich bazach
i podaje różnice względem pełnej sieci.

``` r

wynik <- porownaj_bazy(wynik)
summary(wynik)
#> Okno 5 lat (rok_po_publikacji)
#> 
#>        baza cele ok srednia_DI srednia_D srednia_C srednia_D_minus_C
#>       pelna   12 10     0.0204     0.646    0.0481             0.598
#>      bez_10   12 10     0.0421     0.568    0.0347             0.533
#>      bez_30   12 10     0.1420     0.596    0.0243             0.572
#>  bez_zrodel   12 10     0.1480     0.712    0.0350             0.677
#> 
#> Statusy celow
#>        baza brak_rekordu_celu brak_zrodel niepelne_zrodla ok
#>      bez_10                 1           1               0 10
#>      bez_30                 0           1               1 10
#>  bez_zrodel                 0           1               0 10
#>       pelna                 0           1               0 10
#>  zerowy_mianownik_zrodla
#>                        0
#>                        0
#>                        1
#>                        1
#> 
#> Kompletnosc danych (sumy po celach)
#>        baza zrodla_bez_rekordu cytujace_bez_roku
#>      bez_10                  0                 0
#>      bez_30                  1                 0
#>  bez_zrodel                  0                 0
#>       pelna                  0                 0
wynik$porownanie_baz$wylaczone
#>   cel       baza                  status
#> 1 c02      pelna zerowy_mianownik_zrodla
#> 2 c02 bez_zrodel zerowy_mianownik_zrodla
#> 3 c03     bez_30         niepelne_zrodla
#> 4 c04      pelna             brak_zrodel
#> 5 c04     bez_10             brak_zrodel
#> 6 c04     bez_30             brak_zrodel
#> 7 c04 bez_zrodel             brak_zrodel
#> 8 c05     bez_10       brak_rekordu_celu
plot(wynik, typ = "bazy")
```

![](poradnik_files/figure-html/unnamed-chunk-7-1.png)

## Konwencja początku okna

Konwencja `"bez_ograniczenia"` obejmuje także prace z roku publikacji i
wcześniejsze, które cytują wyłącznie źródła. Zmienia to przede wszystkim
liczność $`N_k`$.

``` r

brief <- oblicz_di(siec, dane$cele, bazy = "pelna")
autorzy <- oblicz_di(siec, dane$cele, bazy = "pelna",
                     poczatek_okna = "bez_ograniczenia")
data.frame(cel = brief$globalne$cel,
           Nk_rok_po = brief$globalne$Nk,
           Nk_bez_ograniczenia = autorzy$globalne$Nk,
           DI_rok_po = round(brief$globalne$DI, 3),
           DI_bez_ograniczenia = round(autorzy$globalne$DI, 3))
#>    cel Nk_rok_po Nk_bez_ograniczenia DI_rok_po DI_bez_ograniczenia
#> 1  c01        47                  65    -0.058              -0.056
#> 2  c02        56                  72     0.000               0.000
#> 3  c03        43                  60     0.075               0.083
#> 4  c04         0                   0     1.000               1.000
#> 5  c05        28                  42     0.125               0.079
#> 6  c06        39                  53     0.196               0.157
#> 7  c07        52                  65     0.016              -0.013
#> 8  c08        35                  48    -0.043              -0.048
#> 9  c09        37                  53    -0.242              -0.193
#> 10 c10        42                  64     0.055               0.013
#> 11 c11        48                  62    -0.020              -0.030
#> 12 c12        51                  71     0.098               0.072
```
