# Rejestr poleceń wydanych agentowi

Pakiet: `PrzelomoweR` (praca licencjacka, EPI UJ) Repozytorium:
`samisamisamisami333/PrzelomoweR`

Zasada prowadzenia (Aneks D): każdy wpis zawiera nazwę i wersję agenta,
cel, pełną treść polecenia, opis zmian własnych, weryfikację z
rzeczywistym wynikiem poleceń oraz oznaczenie, czy wpis trafia do aneksu
pracy (`tak` albo `nie`). Rejestr dotyczy wyłącznie budowy pakietu i
aplikacji; korektę językową własnego tekstu pracy wpisuje się do
oświadczenia w aneksie pracy.

## 2026-12-20

Plik instrukcji repozytorium `.github/copilot-instructions.md`

**Agent.** Gemini (czat webowy, brak dostępu do repozytorium i
uruchomienia R)

**Cel.** Przygotowanie pliku `.github/copilot-instructions.md` oraz
dostosowanie struktury `rejestr-polecen.md` do szablonu z Aneksu D
podręcznika.

**Polecenie.** (Przekazanie PDF „Aneks D Praca z agentem
programistycznym nad pakietem”.) to jest aneks d

**Zmiany własne.** Zastąpiono wcześniejszy szablon tabelaryczny rejestru
układem wpisów z Aneksu D (`Agent`, `Cel`, `Polecenie`, `Zmiany własne`,
`Weryfikacja`, `Aneks`). Usunięto wpis dotyczący redakcji tekstu wstępu
(przenoszony do oświadczenia, poza rejestrem). W pliku instrukcji
usunięto puste nawiasy kwadratowe i dostosowano opis katalogów `tools/`
oraz `inst/shiny-app/` do aktualnej zawartości gałęzi `main`.

**Weryfikacja.**
`grep("github", readLines(".Rbuildignore"), value = TRUE)` zwróciło
`"^\\.github$"`,
`grep("rejestr", readLines(".Rbuildignore"), value = TRUE)` zwróciło
`"^rejestr-polecen\\.md$"`. Polecenie `devtools::check()` (R 4.6.2,
macOS Sequoia 15.7.7, opcje `--no-manual --as-cran`, czas 18 s)
zakończyło się wynikiem `0 errors | 0 warnings | 0 notes` (pominięto
automatyczną redokumentację z powodu różnicy wersji `roxygen2`:
zainstalowana 8.1.2, zadeklarowana 7.3.3 — bloki roxygen2 nie były
zmieniane).

**Aneks.** tak
