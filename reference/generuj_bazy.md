# Generowanie sieci cytowan o znanej strukturze i jej wersji w kilku bazach

Procedura tworzy publikacje analizowane (cele), ich zrodla oraz prace
pozniejsze, ktore cytuja cel, jego zrodla albo jedno i drugie. Pelna
siec stanowi prawde konstrukcyjna: licznosci \\N_i, N_j, N_k\\, \\NF_i,
NB_i, NR_i\\ oraz miary \\DI\\, \\D\\, \\C\\ sa wyznaczane wprost z
macierzy losowania, niezaleznie od funkcji obliczeniowych pakietu. Z
pelnej sieci powstaja trzy umowne bazy o ograniczonym pokryciu.

## Usage

``` r
generuj_bazy(
  ziarno = 202714,
  liczba_celow = 30,
  liczba_zrodel = 8,
  liczba_przyszlych = 300,
  okno = 5
)
```

## Arguments

- ziarno:

  Ziarno generatora liczb losowych. Stan generatora w sesji uzytkownika
  zostaje przywrocony po zakonczeniu losowania.

- liczba_celow:

  Liczba publikacji analizowanych, co najmniej 5.

- liczba_zrodel:

  Liczba zrodel kazdego celu (poza celem 4).

- liczba_przyszlych:

  Liczba prac pozniejszych losowanych dla kazdego celu.

- okno:

  Okno cytowan, dla ktorego liczona jest prawda konstrukcyjna.

## Value

Lista ze skladnikami:

- krawedzie:

  ramka danych `baza`, `cytujacy`, `cytowany` dla wszystkich baz

- publikacje:

  ramka danych `baza`, `id`, `rok`

- dopasowanie:

  ramka danych `cel`, `baza`, `id`

- cele:

  wektor identyfikatorow celow

- prawda:

  ramka danych z licznosciami i miarami pelnej sieci dla obu konwencji
  poczatku okna

- usuniete:

  ramka danych krawedzi usunietych w kazdej bazie

- parametry:

  lista argumentow wywolania

## Details

Dla celu \\t\\ z rokiem \\y_t \sim U\\2010, \ldots, 2015\\\\:

- sklonnosc do cytowania celu \\\pi_t \sim Beta(1, 6)\\,

- sklonnosc do wspolcytowania \\\kappa_t \sim Beta(1, 2)\\,

- popularnosc zrodla \\i = 1, \ldots, n\\: \\z_i = 2.4^2 / (1.4 + i)^2\\
  (rozklad typu Zipfa, \\z_1 = 1\\),

- kazda z `liczba_przyszlych` prac ma przesuniecie roku \\\delta \in
  \\-3, \ldots, 7\\\\ z prawdopodobienstwem proporcjonalnym do
  \\\exp(-(\delta - 2)^2 / 8)\\,

- praca z \\\delta \ge 0\\ cytuje cel z prawdopodobienstwem \\\pi_t\\;
  praca z \\\delta \< 0\\ nie cytuje celu,

- praca cytujaca cel cytuje zrodlo \\i\\ z prawdopodobienstwem \\\min(1,
  \kappa_t z_i)\\, pozostale prace z prawdopodobienstwem \\0.25 z_i\\,

- rok zrodla \\y_t - U\\4, \ldots, 12\\\\, wczesniejszy od wszystkich
  prac pozniejszych.

Przypadki brzegowe wbudowane w konstrukcje: cel 1 ma zrodlo bez cytowan
(ostatnie zrodlo), cel 2 nie ma prac cytujacych i ma zrodlo bez cytowan
(\\T_i = 0\\), rekord pierwszego zrodla celu 3 jest nieobecny w bazie
`bez_30`, cel 4 nie ma zrodel, cel 5 jest nieobecny w bazie `bez_10`.
Bazy: `pelna` (cala siec), `bez_10` i `bez_30` (losowe usuniecie 10% i
30% krawedzi), `bez_zrodel` (usuniecie 30% krawedzi wskazujacych zrodla
i 5% pozostalych). Kolejnosc losowania z ziarnem `ziarno`: parametry
celow, nastepnie cele po kolei (lata prac, cytowania celu, cytowania
zrodel, lata zrodel). Usuniecia krawedzi sa losowane z ziarnem
`ziarno + 1` dla kolejnych baz.

## Examples

``` r
dane <- generuj_bazy(liczba_celow = 6, liczba_przyszlych = 50)
table(dane$krawedzie$baza)
#> 
#>     bez_10     bez_30 bez_zrodel      pelna 
#>        208        157        165        230 
head(dane$prawda)
#>   cel     poczatek_okna n_zrodel Ni Nj Nk          DI         D          C
#> 1 c01 rok_po_publikacji        8  1  0 19  0.05000000 0.5971154 0.00000000
#> 2 c01  bez_ograniczenia        8  1  0 23  0.04166667 0.5684524 0.00000000
#> 3 c02 rok_po_publikacji        8  0  0 18  0.00000000        NA         NA
#> 4 c02  bez_ograniczenia        8  0  0 25  0.00000000        NA         NA
#> 5 c03 rok_po_publikacji        8 10 10  8  0.00000000 0.8718178 0.06659799
#> 6 c03  bez_ograniczenia        8 11 14 12 -0.08108108 0.8596062 0.07423077
#>   D_okreslone C_okreslone
#> 1   0.5971154  0.00000000
#> 2   0.5684524  0.00000000
#> 3   0.0000000  0.00000000
#> 4   0.0000000  0.00000000
#> 5   0.8718178  0.06659799
#> 6   0.8596062  0.07423077
```
