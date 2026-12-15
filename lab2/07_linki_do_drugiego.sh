#!/bin/bash
# Wypisuje dowiązania symboliczne z katalogu $1 wskazujące na pliki regularne w katalogu $2.
# Użycie: 07_linki_do_drugiego.sh KATALOG1 KATALOG2

if [ $# -ne 2 ]; then
    echo "Użycie: $0 KATALOG1 KATALOG2" >&2
    exit 1
fi
if [ ! -d "$1" ] || [ ! -d "$2" ]; then
    echo "Błąd: oba argumenty muszą być katalogami" >&2
    exit 1
fi

drugi=$(readlink -f "$2")
for plik in "$1"/*; do
    # -f podąża za dowiązaniem, więc sprawdza typ obiektu docelowego
    if [ -L "$plik" ] && [ -f "$plik" ]; then
        cel=$(readlink -f "$plik")
        if [ "$(dirname "$cel")" = "$drugi" ]; then
            echo "$plik"
        fi
    fi
done
