#!/bin/bash
# Kasuje pliki *.old w katalogu $1, a potem do nazw plików z prawem odczytu i zapisu dopisuje .old.
# Użycie: 03_dodaj_old.sh KATALOG

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

for plik in "$1"/*.old; do
    if [ -f "$plik" ]; then
        rm -f "$plik"
    fi
done

for plik in "$1"/*; do
    if [ -f "$plik" ] && [ -r "$plik" ] && [ -w "$plik" ]; then
        mv "$plik" "$plik.old"
    fi
done
