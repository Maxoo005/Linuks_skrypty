#!/bin/bash
# Łączy wszystkie pliki z katalogu $1 o rozszerzeniu $2 i wypisuje wynik na stdout.
# Użycie: 01_polacz_pliki.sh KATALOG ROZSZERZENIE > wynik

if [ $# -ne 2 ]; then
    echo "Użycie: $0 KATALOG ROZSZERZENIE" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

for plik in "$1"/*."$2"; do
    if [ -f "$plik" ]; then
        echo "===== $(basename "$plik") ====="
        cat "$plik"
    fi
done
