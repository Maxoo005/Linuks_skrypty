#!/usr/bin/env python3
# Przerabia w katalogu (argument 1) dowiązania symboliczne do plików regularnych, do których
# nie mamy prawa zapisu, na dowiązania ze ścieżką bezwzględną. Użycie: 01_na_bezwzgledne.py KATALOG
import os
import sys

if len(sys.argv) != 2:
    print("Użycie: 01_na_bezwzgledne.py KATALOG", file=sys.stderr)
    sys.exit(1)
katalog = sys.argv[1]
if not os.path.isdir(katalog):
    print("Błąd: " + katalog + " nie jest katalogiem", file=sys.stderr)
    sys.exit(1)

for nazwa in os.listdir(katalog):
    sciezka = os.path.join(katalog, nazwa)
    # isfile i access podążają za dowiązaniem, więc sprawdzają plik docelowy
    if os.path.islink(sciezka) and os.path.isfile(sciezka) and not os.access(sciezka, os.W_OK):
        cel = os.path.realpath(sciezka)
        os.remove(sciezka)
        os.symlink(cel, sciezka)
        print(sciezka + " -> " + cel)
