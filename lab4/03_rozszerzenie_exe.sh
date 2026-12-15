#!/bin/bash
# Wypisuje pliki regularne z drzewa $1, które mają wśród rozszerzeń "exe" (np. a.exe, a.exe.gz, a.tar.exe).
# Użycie: 03_rozszerzenie_exe.sh KATALOG

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

find "$1" -type f -printf '%f\t%p\n' | awk -F'\t' '
{
    nazwa = $1
    # kropka na początku nazwy (plik ukryty) nie zaczyna rozszerzenia
    sub(/^\./, "", nazwa)
    # ".exe", po którym jest kolejna kropka albo koniec nazwy
    if (nazwa ~ /\.exe(\.|$)/)
        print $2
}'
