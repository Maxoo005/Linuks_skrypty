#!/bin/bash
# Dopisuje do nazw plików wykonywalnych z katalogu $1 numer (.1, .2, ...) według wielkości, od najmniejszego.
# Użycie: 06_numeruj_wykonywalne.sh KATALOG

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

nr=1
# ls -Sr sortuje rosnąco według wielkości (find jest w tym laboratorium zabroniony).
# shellcheck disable=SC2012
ls -Sr "$1" | while read -r nazwa; do
    plik="$1/$nazwa"
    if [ -f "$plik" ] && [ -x "$plik" ]; then
        mv "$plik" "$plik.$nr"
        nr=$((nr + 1))
    fi
done
