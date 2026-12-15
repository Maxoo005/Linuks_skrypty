#!/bin/bash
# Listuje zawartość katalogu $1 razem z podkatalogami (ścieżki względne), do głębokości $2.
# Użycie: 10_listuj_drzewo.sh KATALOG GLEBOKOSC  (trzeci argument dodaje tylko wywołanie rekurencyjne)

if [ $# -lt 2 ] || [ $# -gt 3 ]; then
    echo "Użycie: $0 KATALOG GLEBOKOSC" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi
# test zwraca błąd także wtedy, gdy $2 nie jest liczbą
if ! [ "$2" -ge 0 ] 2>/dev/null; then
    echo "Błąd: głębokość musi być liczbą >= 0" >&2
    exit 1
fi

prefiks="$3"
for plik in "$1"/*; do
    if [ ! -e "$plik" ] && [ ! -L "$plik" ]; then
        continue
    fi
    nazwa=$(basename "$plik")
    echo "$prefiks$nazwa"
    # Skrypt wywołuje sam siebie dla podkatalogu, z głębokością mniejszą o 1.
    if [ -d "$plik" ] && [ ! -L "$plik" ] && [ "$2" -gt 0 ]; then
        bash "$0" "$plik" $(($2 - 1)) "$prefiks$nazwa/"
    fi
done
