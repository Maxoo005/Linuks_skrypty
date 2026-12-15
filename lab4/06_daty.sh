#!/bin/bash
# Wypisuje plik $1 z datami dd.mm.rrrr zamienionymi na rr/mm/dd (plik nie jest zmieniany).
# Użycie: 06_daty.sh PLIK
# Nie sprawdzamy, czy dzień i miesiąc mają sensowne wartości.

if [ $# -ne 1 ]; then
    echo "Użycie: $0 PLIK" >&2
    exit 1
fi
if [ ! -f "$1" ]; then
    echo "Błąd: brak pliku $1" >&2
    exit 1
fi

# \< i \> to granice słowa, żeby nie ruszać np. 123.45.67890.
# Grupy: 1 = dzień, 2 = miesiąc, 3 = dwie ostatnie cyfry roku.
awk '{
    print gensub(/\<([0-9]{2})\.([0-9]{2})\.[0-9]{2}([0-9]{2})\>/, "\\3/\\2/\\1", "g")
}' "$1"
