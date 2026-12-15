#!/bin/bash
# Przenosi zawartość podkatalogów katalogu $1 do $1 i usuwa te podkatalogi (tylko jeden poziom).
# Użycie: 13_splaszcz_podkatalogi.sh KATALOG

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

for podkatalog in "$1"/*; do
    if [ -d "$podkatalog" ] && [ ! -L "$podkatalog" ]; then
        for plik in "$podkatalog"/*; do
            if [ -e "$plik" ] || [ -L "$plik" ]; then
                mv -n "$plik" "$1"/
            fi
        done
        # rmdir nie usunie katalogu, w którym coś zostało (konflikt nazw, pliki ukryte) i wypisze błąd.
        rmdir "$podkatalog"
    fi
done
