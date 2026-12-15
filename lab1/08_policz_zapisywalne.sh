#!/bin/bash
# Liczy pliki w katalogu $1, do których mamy prawo zapisu.
# Użycie: 08_policz_zapisywalne.sh KATALOG

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

licznik=0
for plik in "$1"/*; do
    if [ -f "$plik" ] && [ -w "$plik" ]; then
        licznik=$((licznik + 1))
    fi
done
echo "$licznik"
