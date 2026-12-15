#!/bin/bash
# Wypisuje podkatalogi katalogu $1, które nie zawierają plików wykonywalnych.
# Użycie: 16_bez_wykonywalnych.sh KATALOG
# Plik wykonywalny = plik regularny z prawem x; katalogi (mają x) i dowiązania symboliczne się nie liczą.

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

for podkatalog in "$1"/*; do
    if [ ! -d "$podkatalog" ] || [ -L "$podkatalog" ]; then
        continue
    fi
    ma_wykonywalny=0
    for plik in "$podkatalog"/*; do
        if [ -f "$plik" ] && [ ! -L "$plik" ] && [ -x "$plik" ]; then
            ma_wykonywalny=1
        fi
    done
    if [ $ma_wykonywalny -eq 0 ]; then
        echo "$podkatalog"
    fi
done
