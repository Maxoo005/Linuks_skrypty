#!/bin/bash
# Wypisuje nazwy plików (bez rozszerzeń) powtarzające się w drzewie $1, a pod każdą listę ścieżek.
# Użycie: 01_powtarzajace_nazwy.sh KATALOG

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

# find wysyła "nazwa<TAB>ścieżka", awk grupuje ścieżki według nazwy bez rozszerzeń.
find "$1" -type f -printf '%f\t%p\n' | awk -F'\t' '
{
    # rdzeń nazwy: wszystko do pierwszej kropki (kropka na początku nie jest rozszerzeniem)
    match($1, /^\.?[^.]*/)
    rdzen = substr($1, 1, RLENGTH)
    ile[rdzen]++
    sciezki[rdzen] = sciezki[rdzen] "\n    " $2
}
END {
    for (rdzen in ile)
        if (ile[rdzen] > 1)
            print rdzen ":" sciezki[rdzen]
}'
