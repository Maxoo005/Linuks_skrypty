#!/bin/bash
# Ustawia czas modyfikacji na bieżący dla plików z katalogu $1, do których mamy prawo zapisu.
# Użycie: 15_dotknij_zapisywalne.sh KATALOG

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

for plik in "$1"/*; do
    if [ -f "$plik" ] && [ -w "$plik" ]; then
        touch "$plik"
    fi
done
