#!/bin/bash
# Sprawdza, czy dowiązanie symboliczne $1 wskazuje na obiekt $2 (porównuje ścieżki kanoniczne).
# Użycie: 03_czy_wskazuje.sh DOWIAZANIE OBIEKT   (kod wyjścia 0 = tak, 1 = nie)

if [ $# -ne 2 ]; then
    echo "Użycie: $0 DOWIAZANIE OBIEKT" >&2
    exit 2
fi
if [ ! -L "$1" ]; then
    echo "Błąd: $1 nie jest dowiązaniem symbolicznym" >&2
    exit 2
fi
if [ ! -e "$2" ]; then
    echo "Błąd: obiekt $2 nie istnieje" >&2
    exit 2
fi

if [ "$(readlink -f "$1")" = "$(readlink -f "$2")" ]; then
    echo "TAK"
    exit 0
else
    echo "NIE"
    exit 1
fi
