#!/bin/bash
# Wypisuje podkatalogi katalogu $1 zawierające dowiązania symboliczne do obiektów leżących w $1.
# Użycie: 02_podkatalogi_z_linkami.sh KATALOG

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

katalog=$(readlink -f "$1")
for podkatalog in "$1"/*; do
    if [ ! -d "$podkatalog" ] || [ -L "$podkatalog" ]; then
        continue
    fi
    for plik in "$podkatalog"/*; do
        if [ -L "$plik" ] && [ -e "$plik" ]; then
            cel=$(readlink -f "$plik")
            if [ "$(dirname "$cel")" = "$katalog" ]; then
                echo "$podkatalog"
                break
            fi
        fi
    done
done
