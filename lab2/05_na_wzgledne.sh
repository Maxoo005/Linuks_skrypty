#!/bin/bash
# Przerabia w katalogu $1 dowiązania symboliczne wskazujące na obiekty w $1 na dowiązania ze ścieżką względną.
# Użycie: 05_na_wzgledne.sh KATALOG

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

katalog=$(readlink -f "$1")
for plik in "$1"/*; do
    if [ -L "$plik" ] && [ -e "$plik" ]; then
        cel=$(readlink -f "$plik")
        if [ "$(dirname "$cel")" = "$katalog" ]; then
            # Obiekt leży w tym samym katalogu, więc ścieżka względna to po prostu jego nazwa.
            rm "$plik"
            ln -s "$(basename "$cel")" "$plik"
        fi
    fi
done
