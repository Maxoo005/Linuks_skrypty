#!/usr/bin/env python3
# Zamienia w katalogu (argument 1) dowiązania symboliczne do plików regularnych z tego katalogu
# na dowiązania twarde. Użycie: 02_na_twarde.py KATALOG
import os
import sys

if len(sys.argv) != 2:
    print("Użycie: 02_na_twarde.py KATALOG", file=sys.stderr)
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
            os.remove(sciezka)
            os.link(cel, sciezka)
            print(sciezka + " => " + cel)
