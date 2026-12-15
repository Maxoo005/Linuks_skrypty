#!/bin/bash
# Kopiuje drzewo $1 do nowego katalogu $2: pliki regularne, katalogi i dowiązania wskazujące
# do wnętrza drzewa (w kopii ze ścieżką względną). Dowiązania wskazujące na zewnątrz są pomijane.
# Użycie: 04_kopiuj_drzewo.sh ZRODLO CEL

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

zrodlo=$(readlink -f "$1")
mkdir "$2"
find "$zrodlo" -mindepth 1 -printf '%y %P\n' | while read -r typ sciezka; do
    if [ "$typ" = d ]; then
        mkdir "$2/$sciezka"
    elif [ "$typ" = f ]; then
        cp -p "$zrodlo/$sciezka" "$2/$sciezka"
    elif [ "$typ" = l ] && [ -e "$zrodlo/$sciezka" ]; then
        obiekt=$(readlink -f "$zrodlo/$sciezka")
        case "$obiekt" in
            "$zrodlo" | "$zrodlo"/*)
                # Struktura kopii jest taka sama, więc ścieżkę względną liczymy w oryginale.
                wzgledna=$(realpath --relative-to="$(dirname "$zrodlo/$sciezka")" "$obiekt")
                ln -s "$wzgledna" "$2/$sciezka"
                ;;
        esac
    fi
done
