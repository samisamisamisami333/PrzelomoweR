# Algorytm

Strona opisuje metodę zaimplementowaną w pakiecie: zbiory prac
cytujących, wzory wskaźników, konwencje okna cytowań i granice
stosowalności. Definicje pochodzą z opisu zbioru CrossDI ([Xu et al.
2025](#ref-xu2025crossdi)), a indeks globalny z pracy Funk and
Owen-Smith ([2017](#ref-funk2017dynamic)).

## Zbiory prac cytujących

Sieć cytowań jest skierowana od pracy cytującej do cytowanej. Dla
publikacji $`p`$ ze źródłami $`1, \ldots, n`$ zbiór $`F`$ obejmuje prace
cytujące $`p`$, a zbiór $`B_i`$ prace cytujące źródło $`i`$, w tym samym
oknie cytowań. Zbiory obejmują także prace spoza dziedziny publikacji
$`p`$.

## Indeks globalny

``` math
DI = \frac{N_i - N_j}{N_i + N_j + N_k}, \qquad
N_i = |F \setminus B|, \quad N_j = |F \cap B|, \quad N_k = |B \setminus F|,
```

gdzie $`B = \bigcup_i B_i`$. Indeks porównuje prace cytujące publikację
bez jej źródeł z pracami cytującymi publikację razem ze źródłami, w
odniesieniu do wszystkich prac z otoczenia publikacji. Udziały globalne
$`N_i / (N_i + N_j + N_k)`$ i $`N_j / (N_i + N_j + N_k)`$ różnią się o
$`DI`$.

## Destabilizacja i konsolidacja

``` math
D = \frac{1}{n}\sum_{i=1}^{n}\frac{NF_i}{T_i}, \qquad
C = \frac{1}{n}\sum_{i=1}^{n}\frac{NB_i}{T_i},
```

gdzie $`NF_i = |F \setminus B_i|`$, $`NB_i = |F \cap B_i|`$,
$`NR_i = |B_i \setminus F|`$ i $`T_i = NF_i + NB_i + NR_i`$. Miary
uśredniają udziały liczone dla każdego źródła osobno, z równą wagą
źródeł ([Xu et al. 2025](#ref-xu2025crossdi)). Średnie po źródłach nie
są rozkładem indeksu globalnego: dla $`F = \{a, b\}`$,
$`B_1 = \{a, c\}`$, $`B_2 = \{d\}`$ jest $`DI = 0`$, udziały globalne
wynoszą po $`1/4`$, a $`D = 1/2`$ i $`C = 1/6`$.

## Okno cytowań

Kod autorów zbioru CrossDI obejmuje prace cytujące z lat do $`y_p + Y`$
włącznie, bez dolnej granicy, z wyłączeniem samej publikacji. Konwencja
okna od $`y_p + 1`$ do $`y_p + Y`$ usuwa prace z roku publikacji i prace
wcześniejsze, które mogą cytować wyłącznie źródła. Pakiet udostępnia
obie konwencje argumentem `poczatek_okna`; porównanie publikacji wymaga
tej samej konwencji i tej samej długości okna.

## Granice stosowalności

Wskaźniki opisują wzorce odwołań zarejestrowane w określonej bazie.
Niepełne pokrycie bazy zmienia zbiory $`F`$ i $`B_i`$, a brak rekordu
źródła oznacza brak informacji o jego cytowaniach. Porównanie baz jest
uprawnione na celach poprawnie policzonych we wszystkich bazach, przy
wspólnym oknie i wspólnej regule wyłączeń. Źródło z $`T_i = 0`$ ma
udziały niezdefiniowane; pakiet zwraca wtedy $`D`$ i $`C`$ równe `NA`
oraz osobno średnie po źródłach określonych, zgodne z kodem autorów.
Związek wskaźników z indeksem analizowanym przez Lin et al.
([2026](#ref-lin2026disruption)) wymaga osobnej analizy.

## Bibliografia

Funk, Russell J., and Jason Owen-Smith. 2017. “A Dynamic Network Measure
of Technological Change.” *Management Science* 63 (3): 791–817.
<https://doi.org/10.1287/mnsc.2015.2366>.

Lin, Yiling, Linzhuo Li, and Lingfei Wu. 2026. “The Disruption Index
Measures Displacement Between a Paper and Its Most Cited Reference.”
*Quantitative Science Studies* 7: 229–39.
<https://doi.org/10.1162/QSS.a.409>.

Xu, Shuo, Congcong Wang, Xin An, and Jianhua Liu. 2025. “CrossDI: A
Comprehensive Dataset Crossing Three Databases for Calculating
Disruption Indexes.” *Scientific Data*, ahead of print.
<https://doi.org/10.1038/s41597-025-06232-w>.
