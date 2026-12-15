#!/usr/bin/env python3
# Wypisuje z pliku tekstowego (argument 1) teksty w nawiasach okrągłych, każdy w osobnej linii.
# Nawias musi się zamknąć w tej samej linii; "(" w środku traktujemy jak zwykły znak.
# Użycie: 01_teksty_w_nawiasach.py PLIK
import os
import re
import sys

if len(sys.argv) != 2:
    print("Użycie: 01_teksty_w_nawiasach.py PLIK", file=sys.stderr)
    sys.exit(1)
if not os.path.isfile(sys.argv[1]):
    print("Błąd: brak pliku " + sys.argv[1], file=sys.stderr)
    sys.exit(1)

with open(sys.argv[1], encoding="utf-8") as plik:
    tekst = plik.read()

# "(", potem dowolne znaki oprócz ")" i nowej linii, potem ")"
znalezione = re.findall(r"\([^)\n]*\)", tekst)
if znalezione:
    print("\n".join(znalezione))
