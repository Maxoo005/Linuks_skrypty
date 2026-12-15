#!/bin/bash
# Usuwa z katalogu $1 dowiązania symboliczne wskazujące na obiekty w tym samym katalogu.
# Użycie: 01_usun_linki_wewnetrzne.sh KATALOG

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

katalog=$(readlink -f "$1")
for plik in "$1"/*; do
    # -e sprawdza, czy obiekt docelowy istnieje (dowiązania wiszące pomijamy)
    if [ -L "$plik" ] && [ -e "$plik" ]; then
        cel=$(readlink -f "$plik")
        if [ "$(dirname "$cel")" = "$katalog" ]; then
            rm "$plik"
        fi
    fi
done
