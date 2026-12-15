#!/bin/bash
# Wypisuje z drzewa $1 puste pliki regularne, których właściciel nie ma prawa w ani x,
# a grupa lub inni mają prawo zapisu.
# Użycie: 03_puste_prawa.sh KATALOG

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

# ! -perm /u=wx  -> właściciel nie ma ani w, ani x
# -perm /go=w    -> grupa lub inni mają w
find "$1" -type f -empty ! -perm /u=wx -perm /go=w -print
