#!/bin/bash
# Wypisuje nazwy plików występujących w obu katalogach $1 i $2 (podkatalogi są pomijane).
# Użycie: 12_wspolne_nazwy.sh KATALOG1 KATALOG2

if [ $# -ne 2 ]; then
    echo "Użycie: $0 KATALOG1 KATALOG2" >&2
    exit 1
fi
if [ ! -d "$1" ] || [ ! -d "$2" ]; then
    echo "Błąd: oba argumenty muszą być katalogami" >&2
    exit 1
fi

for plik in "$1"/*; do
    nazwa=$(basename "$plik")
    if [ -e "$plik" ] && [ ! -d "$plik" ] && [ -e "$2/$nazwa" ] && [ ! -d "$2/$nazwa" ]; then
        echo "$nazwa"
    fi
done
