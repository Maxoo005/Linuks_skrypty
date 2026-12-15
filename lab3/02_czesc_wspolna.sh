#!/bin/bash
# Tworzy drzewo $3 z obiektów, które w drzewach $1 i $2 mają tę samą ścieżkę i ten sam typ
# (plik regularny, katalog, dowiązanie). Kopiowane są obiekty z pierwszego drzewa.
# Użycie: 02_czesc_wspolna.sh DRZEWO1 DRZEWO2 WYNIK

if [ $# -ne 3 ]; then
    echo "Użycie: $0 DRZEWO1 DRZEWO2 WYNIK" >&2
    exit 1
fi
if [ ! -d "$1" ] || [ ! -d "$2" ]; then
    echo "Błąd: $1 i $2 muszą być katalogami" >&2
    exit 1
fi
if [ -e "$3" ]; then
    echo "Błąd: $3 już istnieje" >&2
    exit 1
fi

mkdir "$3"
# %y = typ obiektu (f, d, l), %P = ścieżka względem korzenia drzewa
find "$1" -mindepth 1 -printf '%y %P\n' | while read -r typ sciezka; do
    # Jeśli katalog nadrzędny nie trafił do wyniku, to obiekt też nie jest wspólny.
    if [ ! -d "$(dirname "$3/$sciezka")" ]; then
        continue
    fi
    typ2=$(find "$2/$sciezka" -maxdepth 0 -printf '%y' 2>/dev/null)
    if [ "$typ" != "$typ2" ]; then
        continue
    fi
    if [ "$typ" = d ]; then
        mkdir "$3/$sciezka"
    elif [ "$typ" = f ] || [ "$typ" = l ]; then
        cp -P "$1/$sciezka" "$3/$sciezka"
    fi
done
