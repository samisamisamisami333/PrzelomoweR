# Zbior przykladowy pakietu.
#
# Skrypt nie wchodzi w sklad zbudowanego pakietu; zapisuje zbior do katalogu
# data/. Uruchomienie z katalogu glownego pakietu:
#     Rscript -e "devtools::load_all(); source('data-raw/generuj_dane.R')"
#
# Zbior powstaje ta sama procedura co dane eksperymentu (generuj_bazy),
# w mniejszej skali: 10 celow, 8 zrodel, 100 prac pozniejszych na cel,
# cztery bazy o roznym pokryciu. Pelna siec jest prawda konstrukcyjna.

bazy_przyklad <- generuj_bazy(ziarno = 202714, liczba_celow = 10,
                              liczba_przyszlych = 100)

stopifnot(
  setequal(unique(bazy_przyklad$krawedzie$baza),
           c("pelna", "bez_10", "bez_30", "bez_zrodel")),
  length(bazy_przyklad$cele) == 10,
  !any(bazy_przyklad$krawedzie$cytujacy == bazy_przyklad$krawedzie$cytowany),
  nrow(bazy_przyklad$prawda) == 20
)

dir.create("data", showWarnings = FALSE)
save(bazy_przyklad, file = "data/bazy_przyklad.rda",
     compress = "xz", version = 3)

# TODO: osobne skrypty danych empirycznych, poza funkcjami pakietu i testami:
#   - OpenAlex: 20 publikacji z jednego podobszaru nauk spolecznych z 2015 r.,
#     ich zrodla i prace z lat 2016-2020 cytujace publikacje lub jej zrodla;
#     zachowanie surowych odpowiedzi, daty i parametrow pobrania;
#   - CrossDI, wersja 1 (doi:10.6084/m9.figshare.30356599.v1): 10 celow
#     obecnych we wszystkich trzech bazach; uzgodnienie kierunku krawedzi
#     (w plikach CrossDI kolumna cytowana jest pierwsza) i okna z opisem
#     zbioru; reprodukcja wynikow autorow przy poczatek_okna =
#     "bez_ograniczenia".
