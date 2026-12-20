# O serwisie

> Autorem niniejszego serwisu jest **Samuel Łoziński**. Serwis ten
> stanowi integralną część pracy licencjackiej (kierunek: elektroniczne
> przetwarzanie informacji), przygotowanej pod kierunkiem **dr. Marka
> Dei** na Wydziale Zarządzania i Komunikacji Społecznej Uniwersytetu
> Jagiellońskiego.

Nota powyżej jest wymagana Załącznikiem nr 2 do *Standardów prac
dyplomowych na kierunku elektroniczne przetwarzanie informacji*. Ta sama
treść musi znaleźć się w aneksie pracy pisemnej.

## Czym jest ten serwis

Serwis udostępnia narzędzie badawcze powstałe jako projekt dyplomowy:
pakiet języka R do porównawczego liczenia wskaźników przełomowości
publikacji w kilku bazach cytowań. Składa się z trzech części.

Zakładka **Algorytm** opisuje metodę: wzory, założenia, granice
stosowalności i sposób weryfikacji poprawności, wraz z cytowaniami
literatury.

Zakładka **Poradnik** prowadzi przez pełną ścieżkę analizy: od tabel
krawędzi i publikacji, przez indeks globalny i składowe liczone po
źródłach, po porównanie baz o różnym pokryciu.

Zakładka **Aplikacja** pozwala uruchomić narzędzie bez instalowania
czegokolwiek. Obliczenia wykonują się w przeglądarce; dane nie są
nigdzie wysyłane.

Zakładka z dokumentacją funkcji zawiera opis każdej funkcji publicznej
wraz z argumentami, wartością zwracaną i przykładem użycia.

## Instalacja

``` r

# install.packages("remotes")
remotes::install_github("samisamisamisami333/PrzelomoweR")
```

## Jak cytować

``` r

citation("PrzelomoweR")
```

## Licencja i kod źródłowy

Kod udostępniony na licencji GPL-3. Repozytorium:
<https://github.com/samisamisamisami333/PrzelomoweR>.

Dane przykładowe są danymi symulowanymi, wygenerowanymi procedurą
opisaną w repozytorium; nie pochodzą od żadnych osób ani instytucji.

## Kontakt

**Samuel Łoziński**, <samuel.lozinski12@gmail.com>

Instytut Studiów Informacyjnych, Wydział Zarządzania i Komunikacji
Społecznej, Uniwersytet Jagielloński.
