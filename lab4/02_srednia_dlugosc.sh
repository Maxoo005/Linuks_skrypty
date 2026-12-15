#!/bin/bash
# Liczy średnią długość nazw w drzewie $1 osobno dla plików regularnych, katalogów i dowiązań:
# dla nazw pełnych, bez wszystkich rozszerzeń i bez ostatniego rozszerzenia.
# Użycie: 02_srednia_dlugosc.sh KATALOG

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

find "$1" -mindepth 1 \( -type f -o -type d -o -type l \) -printf '%y\t%f\n' | awk -F'\t' '
BEGIN {
    opis["f"] = "pliki regularne"
    opis["d"] = "katalogi"
    opis["l"] = "dowiązania"
}
{
    typ = $1
    nazwa = $2
    ile[typ]++
    pelna[typ] += length(nazwa)

    # bez wszystkich rozszerzeń: do pierwszej kropki, nie licząc kropki na początku
    match(nazwa, /^\.?[^.]*/)
    bez_wszystkich[typ] += RLENGTH

    # bez ostatniego: obcinamy od ostatniej kropki, chyba że to kropka na początku nazwy
    if (match(nazwa, /\.[^.]*$/) && RSTART > 1)
        bez_ostatniego[typ] += RSTART - 1
    else
        bez_ostatniego[typ] += length(nazwa)
}
END {
    for (typ in ile)
        printf "%s: pełne %.2f, bez rozszerzeń %.2f, bez ostatniego rozszerzenia %.2f\n",
            opis[typ], pelna[typ] / ile[typ], bez_wszystkich[typ] / ile[typ], bez_ostatniego[typ] / ile[typ]
}'
