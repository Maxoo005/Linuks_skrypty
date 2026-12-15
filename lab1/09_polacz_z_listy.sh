#!/bin/bash
# Łączy pliki wymienione w pliku $1 (w kolejności listy); wynik zastępuje plik z listą.
# Użycie: 09_polacz_z_listy.sh PLIK_Z_LISTA  (ścieżki na liście są względem katalogu bieżącego)

if [ $# -ne 1 ]; then
    echo "Użycie: $0 PLIK_Z_LISTA" >&2
    exit 1
fi
if [ ! -f "$1" ]; then
    echo "Błąd: brak pliku z listą $1" >&2
    exit 1
fi

# Wynik zbieramy obok, bo lista musi być czytana do końca, zanim ją nadpiszemy.
wynik="$1.tmp"
rm -f "$wynik"
touch "$wynik"
while read -r nazwa; do
    if [ -z "$nazwa" ]; then
        continue
    fi
    if [ -f "$nazwa" ]; then
        echo "===== $nazwa =====" >> "$wynik"
        cat "$nazwa" >> "$wynik"
    else
        echo "Brak pliku: $nazwa" >&2
    fi
done < "$1"
mv "$wynik" "$1"
