# Skrypty systemowe Linux

Rozwiązania zadań z laboratorium z Systemów Operacyjnych: 35 skryptów w Bashu i 5 w Pythonie.
Skrypty operują na plikach, prawach dostępu, dowiązaniach i drzewach katalogów oraz przetwarzają
tekst za pomocą awk i wyrażeń regularnych.

Starałem się pisać kod możliwie prosto, tak żeby każdy skrypt dało się przeczytać od góry do dołu
i wytłumaczyć. Każdy skrypt sprawdza argumenty i zgłasza błędy.

## Zawartość

| Katalog | Temat | Zadań |
|---|---|---|
| `lab1` | proste skrypty: kopiowanie, usuwanie i zmiana nazw plików według praw dostępu | 16 |
| `lab2` | dowiązania symboliczne i porównywanie ścieżek kanonicznych | 7 |
| `lab3` | przeglądanie drzew katalogów za pomocą `find` | 6 |
| `lab4` | przetwarzanie potokowe `find` + `awk`, wyrażenia regularne | 6 |
| `lab5` | Python: dowiązania w jednym katalogu (`os`) | 3 |
| `lab6` | Python: przeglądanie drzewa katalogów (`os.walk`) | 1 |
| `lab7` | Python: wyrażenia regularne (`re`) | 1 |

Każdy plik zaczyna się komentarzem, który opisuje, co skrypt robi i jakie przyjmuje argumenty.

## Środowisko i testy

Wszystko działa w kontenerze Dockera z Ubuntu 24.04. Kontener działa jako zwykły użytkownik, a nie
root, bo root ignoruje prawa dostępu i część zadań dawałaby wtedy złe wyniki.

`testy/smoke.sh` tworzy dane testowe w katalogu tymczasowym, uruchamia na nich każdy skrypt
i sprawdza wynik (72 sprawdzenia). Dodatkowo wszystkie skrypty Bash są sprawdzane ShellCheckiem.
Budowanie obrazu i uruchamianie testów jest w `Makefile`.

## Uwagi

- Prowadzący ustalił zasady dla poszczególnych laboratoriów: w Lab 1–2 nie wolno używać `find`, `grep`
  ani `awk`, a w Lab 4 dane trzeba przetwarzać potokowo, bez plików tymczasowych. Skrypty tych zasad przestrzegają.
- Niektóre zadania były niejednoznaczne. Najważniejsze przyjęte założenia są opisane w komentarzach na początku skryptów.
- Pominąłem rzadkie przypadki brzegowe, np. nazwy plików ze znakiem nowej linii, jeśli ich obsługa
  mocno komplikowała kod.
