#!/bin/bash
# Tworzy w katalogu $1 puste pliki bez prawa zapisu, według listy nazw z pliku $2.
# Użycie: 04_utworz_z_listy.sh KATALOG PLIK_Z_LISTA

if [ $# -ne 2 ]; then
    echo "Użycie: $0 KATALOG PLIK_Z_LISTA" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi
if [ ! -f "$2" ]; then
    echo "Błąd: brak pliku z listą $2" >&2
    exit 1
fi

# Druga część warunku obsługuje ostatnią linię listy bez znaku nowej linii.
while read -r nazwa || [ -n "$nazwa" ]; do
    if [ -z "$nazwa" ]; then
        continue
    fi
    if [ -e "$1/$nazwa" ]; then
        echo "Pomijam $nazwa: już istnieje" >&2
    else
        touch "$1/$nazwa"
        chmod a-w "$1/$nazwa"
    fi
done < "$2"
