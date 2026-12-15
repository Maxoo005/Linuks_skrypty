#!/bin/bash
# Kasuje wszystkie pliki w katalogu $1 poza plikami z prawem wykonywania.
# Użycie: 05_usun_niewykonywalne.sh KATALOG

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

for plik in "$1"/*; do
    if [ -f "$plik" ] && [ ! -x "$plik" ]; then
        rm -f "$plik"
    fi
done
