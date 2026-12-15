#!/usr/bin/env python3
# Przerabia w katalogu (argument 1) dowiązania symboliczne do plików regularnych z tego samego
# katalogu tak, by miały ścieżkę względną. Użycie: 03_na_wzgledne.py KATALOG
import os
import sys

if len(sys.argv) != 2:
    print("Użycie: 03_na_wzgledne.py KATALOG", file=sys.stderr)
    sys.exit(1)
katalog = sys.argv[1]
if not os.path.isdir(katalog):
    print("Błąd: " + katalog + " nie jest katalogiem", file=sys.stderr)
    sys.exit(1)

katalog_kanoniczny = os.path.realpath(katalog)
for nazwa in os.listdir(katalog):
    sciezka = os.path.join(katalog, nazwa)
    if os.path.islink(sciezka) and os.path.isfile(sciezka):
        cel = os.path.realpath(sciezka)
        if os.path.dirname(cel) == katalog_kanoniczny:
            wzgledna = os.path.relpath(cel, katalog_kanoniczny)
            os.remove(sciezka)
            os.symlink(wzgledna, sciezka)
            print(sciezka + " -> " + wzgledna)
