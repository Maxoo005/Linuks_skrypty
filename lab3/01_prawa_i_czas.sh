#!/bin/bash
# Wypisuje z drzewa $1 pliki regularne: właściciel bez prawa x, grupa lub inni z prawem w,
# zmodyfikowane między $2 a 5 minut temu (0 <= $2 <= 5).
# Użycie: 01_prawa_i_czas.sh KATALOG MINUTY

if [ $# -ne 2 ]; then
    echo "Użycie: $0 KATALOG MINUTY" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi
# test zwraca błąd także wtedy, gdy $2 nie jest liczbą
if ! [ "$2" -ge 0 ] 2>/dev/null || [ "$2" -gt 5 ]; then
    echo "Błąd: MINUTY musi być liczbą od 0 do 5" >&2
    exit 1
fi

# ! -mmin +5   -> nie wcześniej niż 5 minut temu
# ! -mmin -$2  -> nie później niż $2 minut temu
find "$1" -type f ! -perm -u=x -perm /go=w ! -mmin +5 ! -mmin -"$2" -print
