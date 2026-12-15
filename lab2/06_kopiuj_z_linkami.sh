#!/bin/bash
# Kopiuje pliki regularne i dowiązania z katalogu $1 do nowego katalogu $2 (bez podkatalogów).
# Dowiązania do plików z $1 wskazują w kopii na kopie, pozostałe na oryginalne obiekty.
# Użycie: 06_kopiuj_z_linkami.sh ZRODLO CEL

if [ $# -ne 2 ]; then
    echo "Użycie: $0 ZRODLO CEL" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi
if [ -e "$2" ]; then
    echo "Błąd: $2 już istnieje" >&2
    exit 1
fi

mkdir "$2"
katalog=$(readlink -f "$1")
for plik in "$1"/*; do
    nazwa=$(basename "$plik")
    if [ -L "$plik" ]; then
        cel=$(readlink -f "$plik")
        # Podkatalogi nie są kopiowane, więc kopię ma tylko plik regularny z $1.
        if [ "$(dirname "$cel")" = "$katalog" ] && [ -f "$cel" ]; then
            ln -s "$(basename "$cel")" "$2/$nazwa"
        else
            ln -s "$cel" "$2/$nazwa"
        fi
    elif [ -f "$plik" ]; then
        cp -p "$plik" "$2/$nazwa"
    fi
done
