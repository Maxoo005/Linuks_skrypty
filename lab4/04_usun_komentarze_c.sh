#!/bin/bash
# Wypisuje plik z programem w C ($1) bez komentarzy postaci //, z pominięciem // wewnątrz łańcuchów "...".
# Użycie: 04_usun_komentarze_c.sh PLIK.c
# Pomijamy rzadkie przypadki: stała znakowa '"' oraz // wewnątrz komentarza /* */.

if [ $# -ne 1 ]; then
    echo "Użycie: $0 PLIK.c" >&2
    exit 1
fi
if [ ! -f "$1" ]; then
    echo "Błąd: brak pliku $1" >&2
    exit 1
fi

# Wyrażenie dopasowuje początek linii aż do pierwszego "//" leżącego poza łańcuchem.
# Przed "//" może stać dowolny ciąg:
#   [^"\/]               - znak, który nie jest cudzysłowem ani ukośnikiem,
#   "([^"\\]|\\.)*"      - cały łańcuch (z sekwencjami typu \"),
#   \/[^\/"]             - pojedynczy ukośnik (np. dzielenie).
awk '{
    if (match($0, /^([^"\/]|"([^"\\]|\\.)*"|\/[^\/"])*\/\//))
        print substr($0, 1, RLENGTH - 2)
    else
        print
}' "$1"
