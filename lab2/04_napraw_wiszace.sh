#!/bin/bash
# Zastępuje w katalogu $1 wiszące dowiązania symboliczne dowiązaniami do samego katalogu $1.
# Użycie: 04_napraw_wiszace.sh KATALOG

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

# Ścieżka bezwzględna, żeby nowe dowiązanie działało niezależnie od miejsca uruchomienia.
katalog=$(readlink -f "$1")
for plik in "$1"/*; do
    if [ -L "$plik" ] && [ ! -e "$plik" ]; then
        rm "$plik"
        ln -s "$katalog" "$plik"
    fi
done
