#!/bin/bash
# Tworzy drzewo $3 zawierające pliki regularne i katalogi z drzew $1 i $2 (bez dowiązań).
# Katalogi o tej samej ścieżce są łączone, plik wygrywa z katalogiem, z dwóch plików kopiowany jest pierwszy.
# Użycie: 06_suma_drzew.sh DRZEWO1 DRZEWO2 WYNIK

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

# Krok 1: pierwsze drzewo.
find "$1" -mindepth 1 \( -type d -o -type f \) -printf '%y %P\n' | while read -r typ sciezka; do
    if [ ! -d "$(dirname "$3/$sciezka")" ]; then
        continue
    fi
    if [ "$typ" = d ]; then
        # Gdy w drugim drzewie jest tu plik, wygrywa plik - katalogu nie tworzymy.
        if [ -f "$2/$sciezka" ] && [ ! -L "$2/$sciezka" ]; then
            continue
        fi
        mkdir "$3/$sciezka"
    else
        cp -p "$1/$sciezka" "$3/$sciezka"
    fi
done

# Krok 2: drugie drzewo - dodajemy tylko to, czego jeszcze nie ma.
find "$2" -mindepth 1 \( -type d -o -type f \) -printf '%y %P\n' | while read -r typ sciezka; do
    if [ ! -d "$(dirname "$3/$sciezka")" ] || [ -e "$3/$sciezka" ]; then
        continue
    fi
    if [ "$typ" = d ]; then
        mkdir "$3/$sciezka"
    else
        cp -p "$2/$sciezka" "$3/$sciezka"
    fi
done
