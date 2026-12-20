# PrzelomoweR: porownawcze liczenie wskaznikow przelomowosci

Pakiet wyznacza wskazniki przelomowosci publikacji w postaci
zdefiniowanej w opisie zbioru CrossDI (Xu, Wang, An i Liu, 2025):
klasyczny indeks \\DI\\ liczony wzgledem sumy zbiorow zrodel publikacji
oraz miary destabilizacji \\D\\ i konsolidacji \\C\\ usredniane po
pojedynczych zrodlach. Zachowuje licznosci i wyniki czastkowe dla
kazdego zrodla, raportuje kompletnosc danych i porownuje bazy cytowan na
wspolnym zbiorze celow i wspolnym oknie cytowan.

## Details

Sciezka analizy:

- [`przygotuj_cytowania`](https://samisamisamisami333.github.io/PrzelomoweR/reference/przygotuj_cytowania.md)
  buduje siec z tabel krawedzi, publikacji i dopasowania celow miedzy
  bazami,

- [`oblicz_di`](https://samisamisamisami333.github.io/PrzelomoweR/reference/oblicz_di.md)
  wyznacza indeks globalny,

- [`oblicz_skladowe`](https://samisamisamisami333.github.io/PrzelomoweR/reference/oblicz_skladowe.md)
  wyznacza indeks globalny oraz licznosci i udzialy dla kazdego zrodla
  wraz z miarami \\D\\ i \\C\\,

- [`porownaj_bazy`](https://samisamisamisami333.github.io/PrzelomoweR/reference/porownaj_bazy.md)
  zestawia bazy na wspolnych celach,

- [`generuj_bazy`](https://samisamisamisami333.github.io/PrzelomoweR/reference/generuj_bazy.md)
  tworzy siec o znanej strukturze i jej wersje o ograniczonym pokryciu.

## References

Xu, S., Wang, C., An, X., Liu, J. (2025). CrossDI: A comprehensive
dataset crossing three databases for calculating disruption indexes.
Scientific Data.
[doi:10.1038/s41597-025-06232-w](https://doi.org/10.1038/s41597-025-06232-w)

Funk, R. J., Owen-Smith, J. (2017). A dynamic network measure of
technological change. Management Science, 63(3), 791–817.
[doi:10.1287/mnsc.2015.2366](https://doi.org/10.1287/mnsc.2015.2366)

## See also

Useful links:

- <https://github.com/samisamisamisami333/PrzelomoweR>

- <https://samisamisamisami333.github.io/PrzelomoweR/>

- Report bugs at
  <https://github.com/samisamisamisami333/PrzelomoweR/issues>

## Author

**Maintainer**: Samuel Łoziński <samuel.lozinski12@gmail.com>

Other contributors:

- Marek Deja ([ORCID](https://orcid.org/0000-0003-0015-2322)) \[thesis
  advisor\]
