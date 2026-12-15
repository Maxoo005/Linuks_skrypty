#!/bin/bash
# Wypisuje z drzewa $1 dowiązania symboliczne do plików regularnych, które może wykonać
# użytkownik uruchamiający skrypt albo właściciel grupowy pliku.
# Użycie: 05_linki_do_wykonywalnych.sh KATALOG

if [ $# -ne 1 ]; then
    echo "Użycie: $0 KATALOG" >&2
    exit 1
fi
if [ ! -d "$1" ]; then
    echo "Błąd: $1 nie jest katalogiem" >&2
    exit 1
fi

# -xtype f: dowiązanie, którego cel jest plikiem regularnym (bez przełączania find w tryb -L)
find "$1" -type l -xtype f -print | while read -r link; do
    # stat -L czyta prawa pliku docelowego, np. -rwxr-x---; 7. znak to prawo x grupy
    grupa_x=$(stat -L -c %A "$link" | cut -c7)
    if [ -x "$link" ] || [ "$grupa_x" = x ] || [ "$grupa_x" = s ]; then
        echo "$link"
    fi
done
