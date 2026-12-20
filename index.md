# PrzelomoweR

[![R-CMD-check](https://github.com/samisamisamisami333/PrzelomoweR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/samisamisamisami333/PrzelomoweR/actions/workflows/R-CMD-check.yaml)

Pakiet języka R do porównawczego liczenia wskaźników przełomowości
publikacji w kilku bazach cytowań. Pakiet wyznacza klasyczny indeks
przełomowości liczony względem sumy źródeł publikacji oraz miary
destabilizacji i konsolidacji uśredniane po pojedynczych źródłach,
zdefiniowane w opisie zbioru CrossDI (Xu i in., 2025). Dla każdej
publikacji i każdego źródła pakiet zachowuje liczności, z których
powstają wskaźniki, oraz informację o kompletności danych w każdej
bazie.

Projekt dyplomowy na kierunku elektroniczne przetwarzanie informacji,
Instytut Studiów Informacyjnych Uniwersytetu Jagiellońskiego. Promotor:
dr Marek Deja.

## Problem badawczy

Indeks przełomowości (Funk i Owen-Smith, 2017) porównuje prace cytujące
publikację z pracami cytującymi jej źródła. Publikacja cytowana bez
swoich źródeł otrzymuje wartość dodatnią, a publikacja cytowana razem ze
źródłami wartość ujemną. Wartość indeksu zależy jednak od sieci cytowań,
z której pochodzi: ta sama publikacja ma w Web of Science, Dimensions i
OpenCitations inny zbiór prac cytujących i inny zbiór źródeł.

Opis zbioru CrossDI wprowadza obok indeksu globalnego dwie miary liczone
osobno dla każdego źródła: destabilizację $`D`$ i konsolidację $`C`$.
Średnia po źródłach nadaje każdemu źródłu równą wagę, więc różnica
$`D - C`$ ma inną konstrukcję niż indeks globalny i w ogólności nie jest
mu równa. Przed interpretacją różnicy między bazami trzeba ustalić, czy
wynika ona z konstrukcji miary, z okna cytowań czy z pokrycia bazy.

Pakiet służy do takiego rozdzielenia. Liczy obie konstrukcje na tych
samych zbiorach, zachowuje wyniki cząstkowe dla każdego źródła, odróżnia
brak rekordu w bazie od źródła bez cytowań i porównuje bazy wyłącznie na
celach poprawnie policzonych we wszystkich bazach. Wskaźniki opisują
wzorce odwołań zarejestrowane w określonej bazie; ocena nowości treści
publikacji wymaga dodatkowych dowodów.

## Metoda

Sieć cytowań jest skierowana od pracy cytującej do cytowanej. Dla
publikacji $`p`$ z rokiem $`y_p`$ i jej źródeł $`1, \ldots, n`$
wszystkie zbiory dotyczą tego samego okna cytowań. $`F`$ oznacza zbiór
prac cytujących $`p`$, a $`B_i`$ zbiór prac cytujących źródło $`i`$.
Sama publikacja $`p`$ nie należy do żadnego ze zbiorów.

**Indeks globalny.** Dla sumy $`B = \bigcup_{i=1}^{n} B_i`$:

``` math
N_i = |F \setminus B|, \qquad N_j = |F \cap B|, \qquad
N_k = |B \setminus F|, \qquad
DI = \frac{N_i - N_j}{N_i + N_j + N_k}.
```

$`N_i`$ liczy prace cytujące publikację bez żadnego z jej źródeł,
$`N_j`$ prace cytujące publikację razem z co najmniej jednym źródłem, a
$`N_k`$ prace cytujące wyłącznie źródła. Praca cytująca kilka źródeł
należy do $`B`$ jeden raz. Wartość $`DI`$ należy do przedziału
$`[-1, 1]`$; przy zerowym mianowniku indeks jest niezdefiniowany.

**Miary po źródłach.** Dla każdego źródła $`i`$:

``` math
NF_i = |F \setminus B_i|, \qquad NB_i = |F \cap B_i|, \qquad
NR_i = |B_i \setminus F|, \qquad T_i = NF_i + NB_i + NR_i.
```

Liczności opisują relację publikacji z jednym źródłem: $`NF_i`$ liczy
prace cytujące publikację bez tego źródła, $`NB_i`$ prace cytujące oba,
$`NR_i`$ prace cytujące wyłącznie źródło.

**Destabilizacja i konsolidacja.**

``` math
D = \frac{1}{n}\sum_{i=1}^{n}\frac{NF_i}{T_i}, \qquad
C = \frac{1}{n}\sum_{i=1}^{n}\frac{NB_i}{T_i}.
```

$`D`$ jest średnim udziałem prac cytujących publikację bez danego
źródła, a $`C`$ średnim udziałem prac cytujących publikację razem ze
źródłem. Każde źródło ma równą wagę, niezależnie od liczby jego cytowań.
Obie miary należą do $`[0, 1]`$, a $`D + C \le 1`$.

**Przykład rozróżniający definicje.** Dla $`F = \{a, b\}`$,
$`B_1 = \{a, c\}`$, $`B_2 = \{d\}`$ suma źródeł daje $`N_i = 1`$,
$`N_j = 1`$, $`N_k = 2`$ i $`DI = 0`$; udziały globalne $`N_i / 4`$ i
$`N_j / 4`$ wynoszą po $`1/4`$. Źródło 1 ma liczności $`(1, 1, 1)`$,
źródło 2 liczności $`(2, 0, 1)`$, więc
$`D = \tfrac12(1/3 + 2/3) = 1/2`$, $`C = \tfrac12(1/3 + 0) = 1/6`$ i
$`D - C = 1/3`$. Przykład występuje w testach pakietu.

**Okno cytowań.** Argument `poczatek_okna` ustala dolną granicę okna o
długości `okno`. Konwencja `"rok_po_publikacji"` obejmuje prace z lat od
$`y_p + 1`$ do $`y_p + \text{okno}`$, jednakowo dla $`F`$ i wszystkich
$`B_i`$. Konwencja `"bez_ograniczenia"` obejmuje prace z lat do
$`y_p + \text{okno}`$ włącznie, także z roku publikacji i wcześniejsze,
czyli prace cytujące źródła przed powstaniem publikacji. Druga konwencja
odpowiada kodowi autorów zbioru CrossDI. W danych CrossDI prace sprzed
okna stanowią znaczną część zbioru $`B`$, więc wybór konwencji istotnie
zmienia $`N_k`$, $`NR_i`$ i wszystkie wskaźniki; porównanie z wynikami
autorów wymaga drugiej konwencji.

**Zerowe mianowniki i braki.** Źródło z $`T_i = 0`$ ma udziały
niezdefiniowane. Podstawowe $`D`$ i $`C`$ są wtedy `NA`, z zachowaniem
mianownika $`n`$; kolumny `D_okreslone` i `C_okreslone` podają średnie
po źródłach z $`T_i > 0`$, czyli konwencję kodu autorów, wraz z liczbą
wyłączonych źródeł. Źródło bez rekordu w bazie jest brakiem informacji:
otrzymuje oznaczenie w tabeli źródeł, a publikacja status
`niepelne_zrodla`. Publikacja bez źródeł ma status `brak_zrodel`, a
$`D`$ i $`C`$ równe `NA`.

**Obliczenie.** Funkcja
[`przygotuj_cytowania()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/przygotuj_cytowania.md)
buduje dla każdej bazy listę źródeł każdej publikacji i listę prac
cytujących każdą publikację. Dla jednego celu koszt jest proporcjonalny
do sumy rozmiarów $`F`$ i zbiorów $`B_i`$; pełna macierz sieci nie
powstaje.

## Procedura generowania danych

Funkcja
[`generuj_bazy()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/generuj_bazy.md)
tworzy sieć o znanej strukturze. Dla celu $`t`$ z rokiem
$`y_t \sim \operatorname{U}\{2010, \ldots, 2015\}`$ losowane są
skłonność do cytowania celu i skłonność do współcytowania:

``` math
\pi_t \sim \operatorname{Beta}(1, 6), \qquad
\kappa_t \sim \operatorname{Beta}(1, 2).
```

Cel ma $`n = 8`$ źródeł o popularności typu Zipfa
$`z_i = 2{,}4^2 / (1{,}4 + i)^2`$, z $`z_1 = 1`$. Każda z 300 prac
późniejszych ma przesunięcie roku $`\delta \in \{-3, \ldots, 7\}`$
względem $`y_t`$, z prawdopodobieństwem

``` math
P(\delta) \propto \exp\left(-\frac{(\delta - 2)^2}{8}\right).
```

Praca z $`\delta \ge 0`$ cytuje cel z prawdopodobieństwem $`\pi_t`$;
praca z $`\delta < 0`$ nie cytuje celu. Praca cytująca cel cytuje źródło
$`i`$ z prawdopodobieństwem $`\min(1, \kappa_t z_i)`$, a pozostałe prace
z prawdopodobieństwem $`0{,}25 \, z_i`$. Rozkład beta daje cele o bardzo
różnej liczbie cytowań (współczynnik zmienności liczby prac cytujących
bliski 1), a popularność Zipfa daje źródła o nierównej liczbie cytowań,
przy której równe wagi źródeł w $`D`$ i $`C`$ mają znaczenie.

Konstrukcja zawiera przypadki brzegowe: źródło bez cytowań, cel bez prac
cytujących ze źródłem bez cytowań ($`T_i = 0`$), brak rekordu źródła w
jednej bazie, cel bez źródeł i cel nieobecny w jednej bazie. Pełna sieć
jest prawdą konstrukcyjną: liczności i miary dla obu konwencji okna są
liczone wprost z macierzy losowania, niezależnie od funkcji pakietu.

Z pełnej sieci powstają trzy umowne bazy: `bez_10` i `bez_30` (losowe
usunięcie 10% i 30% krawędzi) oraz `bez_zrodel` (usunięcie 30% krawędzi
wskazujących źródła i 5% pozostałych). Lista usuniętych krawędzi jest
zachowana. Porównanie takich baz jest eksperymentem z pokryciem, a nie
modelem rzeczywistych różnic między dostawcami danych.

## Instalacja

``` r

# install.packages("remotes")
remotes::install_github("samisamisamisami333/PrzelomoweR")
```

## Przykład

Przykład kontrolny z sekcji o metodzie:

``` r

library(PrzelomoweR)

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
wynik$globalne[c("Ni", "Nj", "Nk", "DI")]
#>   Ni Nj Nk DI
#> 1  1  1  2  0
wynik$po_zrodlach[c("zrodlo", "NF", "NB", "NR", "T")]
#>   zrodlo NF NB NR T
#> 1     r1  1  1  1 3
#> 2     r2  2  0  1 3
wynik$skladowe[c("D", "C", "DI")]
#>     D         C DI
#> 1 0.5 0.1666667  0
```

Porównanie czterech baz na danych przykładowych (10 celów):

``` r

siec <- przygotuj_cytowania(bazy_przyklad$krawedzie,
                            bazy_przyklad$publikacje,
                            bazy_przyklad$dopasowanie)
wynik <- porownaj_bazy(oblicz_skladowe(siec, bazy_przyklad$cele, okno = 5))
wynik
#> Wskazniki przelomowosci
#>   liczba celow: 10, liczba baz: 4, okno: 5 lat (rok_po_publikacji)
#> 
#>        baza cele ok srednia_DI srednia_D srednia_C srednia_D_minus_C
#>       pelna   10  8   -0.00011     0.714    0.0549             0.659
#>      bez_10   10  7    0.06200     0.736    0.0396             0.696
#>      bez_30   10  7    0.18300     0.710    0.0270             0.683
#>  bez_zrodel   10  8    0.21000     0.754    0.0416             0.713
#> 
#> Porownanie baz wzgledem `pelna`: 6 celow w porownaniu, 10 wylaczen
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

``` r

plot(wynik)
```

![Wykres punktowy indeksu DI i różnicy D minus C dla czterech baz, z
przekątną](reference/figures/README-wykres-1.png)

## Struktura pakietu

| Plik | Zawartość |
|----|----|
| `R/siec.R` | [`przygotuj_cytowania()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/przygotuj_cytowania.md): krawędzie, publikacje, usuwanie duplikatów, indeks zbiorów |
| `R/dopasowanie.R` | dopasowanie wspólnego identyfikatora celu do identyfikatora w bazie |
| `R/di.R` | [`oblicz_di()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/oblicz_di.md) i wspólny silnik zbiorów $`F`$, $`B_i`$ w oknie cytowań |
| `R/skladowe.R` | [`oblicz_skladowe()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/oblicz_skladowe.md): liczności po źródłach, $`D`$, $`C`$ |
| `R/porownanie.R` | [`porownaj_bazy()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/porownaj_bazy.md) |
| `R/generator.R` | [`generuj_bazy()`](https://samisamisamisami333.github.io/PrzelomoweR/reference/generuj_bazy.md) i prawda konstrukcyjna |
| `R/metody_s3.R` | metody [`print()`](https://rdrr.io/r/base/print.html), [`summary()`](https://rdrr.io/r/base/summary.html) i [`plot()`](https://rdrr.io/r/graphics/plot.default.html) klasy `przelomowosc`, wydruk sieci |
| `R/dane.R` | dokumentacja zbioru `bazy_przyklad` |
| `data-raw/generuj_dane.R` | skrypt tworzący zbiór przykładowy |
| `tests/testthat/` | testy analityczne, testy własności, prawda konstrukcyjna, kontrakt błędów |
| `vignettes/` | poradnik oraz strony serwisu: algorytm i nota o serwisie |

## Weryfikacja

Testy pakietu mają trzy warstwy. **Przypadki analityczne** porównują
wynik z licznościami wyznaczonymi ręcznie, z rachunkiem w komentarzu
testu: przykład $`F = \{a, b\}`$, $`B_1 = \{a, c\}`$, $`B_2 = \{d\}`$
($`DI = 0`$, $`D = 1/2`$, $`C = 1/6`$), pracę cytującą kilka źródeł,
obie konwencje okna, źródło z $`T_i = 0`$, publikację bez źródeł, zerowy
mianownik globalny i brak rekordu źródła. **Testy własności** porównują
wynik z niezależną implementacją, która przechodzi pętlą po pracach w
oknie tak jak kod autorów zbioru CrossDI, na losowych sieciach i dla obu
konwencji okna; sprawdzają też zakresy miar, równość
$`N_i + N_j = NF_i + NB_i`$ oraz niezależność wyniku od kolejności
krawędzi. **Prawda konstrukcyjna** wymaga zgodności wyników dla pełnej
sieci z licznościami policzonymi wprost z macierzy losowania.

Testy kontraktu błędów opisują reakcję na dane spoza dziedziny metody:
niejednoznaczne dopasowanie celów, brak roku potrzebnego do okna,
niepoprawne okno i powtórzone identyfikatory publikacji.

``` r

devtools::test()
devtools::check()
```

## Literatura

Xu, S., Wang, C., An, X., Liu, J. (2025). CrossDI: A comprehensive
dataset crossing three databases for calculating disruption indexes.
*Scientific Data*. <https://doi.org/10.1038/s41597-025-06232-w>

Funk, R. J., Owen-Smith, J. (2017). A dynamic network measure of
technological change. *Management Science*, 63(3), 791–817.
<https://doi.org/10.1287/mnsc.2015.2366>

Xu, S., Wang, C., An, X., Liu, J. (2025). CrossDI: A comprehensive
dataset crossing three databases for calculating disruption indexes
(wersja 1) \[zbiór danych\]. Figshare.
<https://doi.org/10.6084/m9.figshare.30356599.v1>

## Licencja

GPL-3.
