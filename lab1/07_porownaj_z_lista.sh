#!/bin/bash
# Porównuje zawartość katalogu $1 z listą nazw w pliku $2: wypisuje brakujące w katalogu i nieobecne na liście.
# Użycie: 07_porownaj_z_lista.sh KATALOG PLIK_Z_LISTA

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

echo "Brakujące w katalogu:"
while read -r nazwa; do
    if [ -n "$nazwa" ] && [ ! -e "$1/$nazwa" ]; then
        echo "$nazwa"
    fi
done < "$2"

echo "Nie ma na liście:"
for plik in "$1"/*; do
    if [ ! -e "$plik" ]; then
        continue
    fi
    nazwa=$(basename "$plik")
    jest=0
    while read -r pozycja; do
        if [ "$pozycja" = "$nazwa" ]; then
            jest=1
        fi
    done < "$2"
    if [ $jest -eq 0 ]; then
        echo "$nazwa"
    fi
done
