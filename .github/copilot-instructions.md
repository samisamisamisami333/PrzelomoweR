# Instrukcje dla agenta: pakiet PrzelomoweR

## Kontekst projektu
Pakiet jezyka R implementujacy metode opisana w artykule:
Xu, S., Wang, C., An, X., Liu, J. (2025). CrossDI: A comprehensive dataset
crossing three databases for calculating disruption indexes. Scientific Data.
DOI: 10.1038/s41597-025-06232-w.
(Klasyczny indeks globalny DI pochodzi z: Funk, R. J., Owen-Smith, J., 2017,
Management Science, 63(3), 791-817, DOI: 10.1287/mnsc.2015.2366.)
Powstaje jako projekt dyplomowy na kierunku elektroniczne przetwarzanie
informacji w Instytucie Studiow Informacyjnych Uniwersytetu Jagiellonskiego.

Kontrakt algorytmu jest w pliku SPEC.md. SPEC.md jest dokumentem nadrzednym
wobec kodu: gdy kod i specyfikacja sie rozchodza, blad jest w kodzie.

Uklad repozytorium:
- R/: kod pakietu i bloki dokumentacyjne roxygen2,
- tests/testthat/: testy (trzy warstwy: przypadki analityczne, wlasnosci,
  odpornosc i kontrakt bledow),
- data-raw/: procedura generowania danych przykladowych,
- vignettes/: poradnik i artykuly serwisu,
- inst/: CITATION (docelowo takze inst/shiny-app/ dla aplikacji),
- tools/: skrypty pomocnicze (eksport_shinylive.R; oraz sprawdz.R i wyslij.R
  po skopiowaniu z Aneksu A).

## Konwencje
- Nazwy funkcji i argumentow po polsku, wylacznie znakami ASCII:
  przygotuj_cytowania(), oblicz_di(), oblicz_skladowe(), porownaj_bazy(),
  generuj_bazy(). Nazwy funkcji czasownikowe. Funkcje pomocnicze bez @export.
- Pliki w R/ wylacznie w ASCII: kod, komentarze, bloki roxygen2 i komunikaty.
- Komunikaty po polsku bez znakow diakrytycznych, z call. = FALSE:
  stop("Okno musi byc dodatnia liczba calkowita.", call. = FALSE).
- Dokumentacja w blokach roxygen2. Po zmianie bloku uruchom
  devtools::document(). Nie edytuj recznie plikow man/*.Rd ani NAMESPACE.
- Funkcje z innych pakietow wywoluj jako pakiet::funkcja(). Bez library()
  i require() w R/.
- Obliczenia na wektorach i macierzach, bez petli po wierszach.
- Wynik metody jest obiektem klasy S3 z metodami print(), summary() i plot();
  wykresy w grafice bazowej (graphics::).
- Losowanie wylacznie wewnatrz withr::with_seed(ziarno, ...), z argumentem
  ziarno.
- Testy w testthat, edycja 3.

## Pliki, ktorych nie zmieniasz bez mojej decyzji
Pliki z listy zawieraja ustalenia metodyczne, a nie implementacje:
- SPEC.md: kontrakt algorytmu,
- tests/: wszystkie testy, pliki pomocnicze i migawki,
- data-raw/: procedura generowania danych,
- DESCRIPTION: w szczegolnosci pola Depends, Imports i Suggests oraz Version,
- rejestr-polecen.md: rejestr prowadze sam,
- .github/: przeplywy pracy i plik instrukcji.

Jezeli uwazasz, ze test jest bledny, napisz o tym zamiast go poprawiac.
Jezeli rozwiazanie wymaga nowej zaleznosci, zapytaj zamiast ja dodawac.
Propozycje zmian w DESCRIPTION wpisz do raportu, nie do pliku.

## Czego wymagam po kazdej zmianie
1. Uruchom devtools::test() i pokaz wiersz podsumowania
   [ FAIL ... | WARN ... | SKIP ... | PASS ... ].
2. Jezeli testy nie przechodza, popraw kod, nie test.
3. Przy zmianie sygnatury funkcji zaktualizuj blok roxygen2 i uruchom
   devtools::document().
4. Nie usuwaj sprawdzen warunkow wstepnych, nie zamieniaj bledow na
   ostrzezenia i nie dodawaj skip() do testow.
5. Przed zgloszeniem, ze zadanie jest skonczone, uruchom
   Rscript tools/sprawdz.R (lub devtools::check() do czasu dodania skryptu)
   i pokaz liste kontrolna z konca wydruku. Kazda pozycja [ ] oznacza zadanie
   nieskonczone; kazda pozycje [!] opisz w raporcie.
6. Nie uruchamiaj git commit, git push ani tools/wyslij.R. Zmiany
   zatwierdzam i wysylam sam, po przejrzeniu.

## Zasady recenzentow CRAN
Obowiazuja takze wtedy, gdy pakiet nie trafi do CRAN.
- Kazda funkcja eksportowana ma @return z opisem struktury i znaczenia wyniku.
- Kazda funkcja eksportowana ma @examples, ktory sie wykonuje. \dontrun{} tylko
  dla kodu, ktorego nie da sie wykonac. Wszystkie przyklady razem ponizej
  pieciu sekund.
- print() i cat() tylko w metodach print(), summary() i format().
  Informacje o przebiegu przez message().
- Zmiana par(), options() albo katalogu roboczego wraca do stanu
  poprzedniego przy wyjsciu z funkcji: on.exit(..., add = TRUE) albo
  withr::local_par(), withr::local_options(), withr::local_dir().
- Zapis plikow w przykladach, testach i winietach tylko w tempfile()
  i tempdir(). Funkcja zapisujaca plik dostaje sciezke od uzytkownika.
- Bez set.seed() w funkcjach pakietu: argument ziarno i withr::with_seed().
- Najwyzej dwa rdzenie przy obliczeniach rownoleglych.
- Bez instalowania pakietow. Pakiet z Suggests sprawdzaj przez
  requireNamespace("pakiet", quietly = TRUE).
- Bez zmian w srodowisku globalnym: bez assign() do GlobalEnv, bez <<-
  do zmiennych uzytkownika, bez options(warn = -1), bez q().
- Zasob internetowy niedostepny: zatrzymanie z komunikatem o przyczynie,
  bez ostrzezenia ani bledu sprawdzenia.
- TRUE i FALSE zamiast T i F.

## Kontrakt bledow
Funkcja publiczna sprawdza warunki wstepne na poczatku, przed jakimkolwiek
obliczeniem. Naruszenie warunku zatrzymuje wykonanie komunikatem, ktory mowi,
co jest nie tak i co poprawic. Komunikaty sa w SPEC.md, w sekcji kontraktu
bledow; uzywaj ich doslownie, bo testy sprawdzaja ich tresc.
Zwrocenie wyniku dla danych spoza dziedziny jest gorsze niz odmowa dzialania.

## Zakres pracy
- Pracujesz w plikach R/ i w blokach roxygen2. Winiety i aplikacje zmieniasz
  tylko na wyrazne polecenie.
- Nie piszesz tekstu pracy dyplomowej.
- Nie tworzysz cytowan ani opisow bibliograficznych i nie proponujesz
  powolan na literature. Nie zmieniasz plikow .bib ani inst/CITATION.
  Znacznik @references przepisujesz doslownie z SPEC.md; gdy SPEC.md go nie
  podaje, zostaw komentarz # TODO: opis bibliograficzny z SPEC.md.

## Raport po zadaniu
Na koncu kazdego zadania wypisz:
- liste zmienionych plikow,
- uruchomione polecenia z wynikiem (devtools::test(), Rscript tools/sprawdz.R),
- miejsca, w ktorych SPEC.md nie rozstrzyga sprawy i przyjales zalozenie.

## Cel jakosciowy
R CMD check --as-cran z wynikiem 0 bledow, 0 ostrzezen, 0 uwag na systemach
macOS, Windows i Linux (ciagla integracja w .github/workflows/).