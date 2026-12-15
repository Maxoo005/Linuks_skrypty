#!/bin/bash
# Przenosi pliki z prawem wykonywania z katalogu $1 do katalogu $2 (katalogi zostają).
# Użycie: 02_przenies_wykonywalne.sh ZRODLO CEL

if [ $# -ne 2 ]; then
    echo "Użycie: $0 ZRODLO CEL" >&2
    exit 1
fi
if [ ! -d "$1" ] || [ ! -d "$2" ]; then
    echo "Błąd: oba argumenty muszą być katalogami" >&2
    exit 1
fi

for plik in "$1"/*; do
    if [ -f "$plik" ] && [ -x "$plik" ]; then
        mv "$plik" "$2"/
    fi
done
