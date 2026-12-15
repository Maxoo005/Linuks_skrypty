#!/usr/bin/env python3
# Wypisuje katalogi z drzewa (argument 1), do których nie mamy prawa zapisu i które mają
# co najmniej N podkatalogów (argument 2). Użycie: 01_katalogi_bez_zapisu.py KATALOG N
import os
import sys

if len(sys.argv) != 3:
    print("Użycie: 01_katalogi_bez_zapisu.py KATALOG N", file=sys.stderr)
    sys.exit(1)
katalog = sys.argv[1]
if not os.path.isdir(katalog):
    print("Błąd: " + katalog + " nie jest katalogiem", file=sys.stderr)
    sys.exit(1)
if not sys.argv[2].isdigit():
    print("Błąd: N musi być liczbą całkowitą >= 0", file=sys.stderr)
    sys.exit(1)
minimum = int(sys.argv[2])

# os.walk nie zwraca "." i "..", ale w liście podkatalogów umieszcza też dowiązania
# do katalogów - te odrzucamy, bo nie są podkatalogami.
for sciezka, podkatalogi, pliki in os.walk(katalog):
    prawdziwe = [p for p in podkatalogi if not os.path.islink(os.path.join(sciezka, p))]
    if len(prawdziwe) >= minimum and not os.access(sciezka, os.W_OK):
        print(sciezka)
