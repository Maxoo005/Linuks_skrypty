#!/bin/bash
# Usuwa z katalogu $1 pliki, których nazwy występują w katalogu $2 (jako pliki, nie podkatalogi).
# Użycie: 14_usun_wspolne.sh KATALOG1 KATALOG2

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
    if [ -f "$plik" ] && [ -e "$2/$nazwa" ] && [ ! -d "$2/$nazwa" ]; then
        rm -f "$plik"
    fi
done
