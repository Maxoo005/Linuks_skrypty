#!/bin/bash
# Wypisuje plik tekstowy $1 tak, że każde zdanie zajmuje dokładnie jedną linię.
# Użycie: 05_zdania_w_liniach.sh PLIK
# Koniec zdania to ciąg znaków . ! ? - skróty typu "np." też kończą zdanie (tego nie da się rozstrzygnąć prosto).

if [ $# -ne 1 ]; then
    echo "Użycie: $0 PLIK" >&2
    exit 1
fi
if [ ! -f "$1" ]; then
    echo "Błąd: brak pliku $1" >&2
    exit 1
fi

# Rekordem jest zdanie (RS = znaki końca zdania), RT to znaleziony znak końca (gawk).
awk 'BEGIN { RS = "[.!?]+" }
{
    gsub(/[ \t\n]+/, " ")
    sub(/^ /, "")
    sub(/ $/, "")
    if ($0 != "")
        print $0 RT
}' "$1"
