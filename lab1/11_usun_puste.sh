#!/bin/bash
# Kasuje puste pliki regularne z katalogu $1 (bez dowiązań symbolicznych) i zapisuje ich listę do pliku $2.
# Użycie: 11_usun_puste.sh KATALOG PLIK_Z_RAPORTEM

if [ $# -ne 2 ]; then
    echo "Użycie: $0 KATALOG PLIK_Z_RAPORTEM" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

rm -f "$2"
for plik in "$1"/*; do
    if [ -f "$plik" ] && [ ! -L "$plik" ] && [ ! -s "$plik" ]; then
        rm -f "$plik"
        echo "$plik" >> "$2"
    fi
done
touch "$2"
