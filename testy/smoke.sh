#!/bin/bash
# Testy dymne: tworzy dane w katalogu tymczasowym, uruchamia każdy skrypt i sprawdza efekt.
# Uruchamiać w kontenerze jako zwykły użytkownik: bash testy/smoke.sh

if [ "$(id -u)" -eq 0 ]; then
    echo "Uruchom testy jako zwykły użytkownik (root ignoruje prawa dostępu)." >&2
    exit 1
fi

R=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d)
trap 'chmod -R u+rwx "$T"; rm -rf "$T"' EXIT
BLEDY=0

# Użycie: najpierw warunek, w następnej linii sprawdz "opis".
# Funkcja patrzy na kod wyjścia poprzedniego polecenia ($?).
sprawdz() {
    if [ $? -eq 0 ]; then
        echo "ok   $1"
    else
        echo "FAIL $1"
        BLEDY=$((BLEDY + 1))
    fi
}

# Plik spoza testowanych katalogów, na który wskazują dowiązania "na zewnątrz".
echo zewn > "$T/zewnetrzny"

echo "== Lab 1"
D=$T/l1_01; mkdir "$D"
echo AAA > "$D/a.txt"; echo BBB > "$D/b.txt"; echo CCC > "$D/c.md"
wynik=$(bash "$R/lab1/01_polacz_pliki.sh" "$D" txt)
oczekiwany=$(printf '===== a.txt =====\nAAA\n===== b.txt =====\nBBB')
[ "$wynik" = "$oczekiwany" ]
sprawdz "1.01 łączy tylko pliki .txt z nagłówkami"
! bash "$R/lab1/01_polacz_pliki.sh" "$D" 2>/dev/null
sprawdz "1.01 zły argument -> kod błędu"

D=$T/l1_02; mkdir -p "$D/zr/sub" "$D/cel"
touch "$D/zr/x" "$D/zr/y"; chmod 755 "$D/zr/x"
bash "$R/lab1/02_przenies_wykonywalne.sh" "$D/zr" "$D/cel"
[ -f "$D/cel/x" ] && [ ! -e "$D/zr/x" ]
sprawdz "1.02 przeniesiony plik wykonywalny"
[ -f "$D/zr/y" ] && [ -d "$D/zr/sub" ]
sprawdz "1.02 zwykły plik i katalog zostały"

D=$T/l1_03; mkdir "$D"
touch "$D/f1" "$D/f2.old" "$D/ro"; chmod 444 "$D/ro"
bash "$R/lab1/03_dodaj_old.sh" "$D"
[ -f "$D/f1.old" ] && [ ! -e "$D/f1" ]
sprawdz "1.03 f1 -> f1.old"
[ ! -e "$D/f2.old" ] && [ ! -e "$D/f2.old.old" ]
sprawdz "1.03 stary .old skasowany"
[ -f "$D/ro" ]
sprawdz "1.03 plik tylko do odczytu bez zmian"

D=$T/l1_04; mkdir "$D"
echo X > "$D/istn"
printf 'n1\nistn\nn2' > "$T/lista04"
bash "$R/lab1/04_utworz_z_listy.sh" "$D" "$T/lista04" 2>/dev/null
[ -f "$D/n1" ] && [ -f "$D/n2" ] && [ ! -s "$D/n1" ]
sprawdz "1.04 utworzone puste pliki (także z ostatniej linii)"
[ ! -w "$D/n1" ] && [ ! -w "$D/n2" ]
sprawdz "1.04 nowe pliki bez prawa zapisu"
[ "$(cat "$D/istn")" = X ]
sprawdz "1.04 istniejący plik nienadpisany"

D=$T/l1_05; mkdir "$D"
touch "$D/e" "$D/n"; chmod 755 "$D/e"
bash "$R/lab1/05_usun_niewykonywalne.sh" "$D"
[ -f "$D/e" ] && [ ! -e "$D/n" ]
sprawdz "1.05 został tylko wykonywalny"

D=$T/l1_06; mkdir "$D"
printf '%100s' x > "$D/duzy"; printf '%10s' x > "$D/maly"; touch "$D/zwykly"
chmod 755 "$D/duzy" "$D/maly"
bash "$R/lab1/06_numeruj_wykonywalne.sh" "$D"
[ -f "$D/maly.1" ] && [ -f "$D/duzy.2" ]
sprawdz "1.06 numeracja według wielkości"
[ -f "$D/zwykly" ]
sprawdz "1.06 plik niewykonywalny bez numeru"

D=$T/l1_07; mkdir "$D"
touch "$D/a" "$D/b"; printf 'b\nc\n' > "$T/lista07"
wynik=$(bash "$R/lab1/07_porownaj_z_lista.sh" "$D" "$T/lista07")
oczekiwany=$(printf 'Brakujące w katalogu:\nc\nNie ma na liście:\na')
[ "$wynik" = "$oczekiwany" ]
sprawdz "1.07 brakujące i spoza listy"

D=$T/l1_08; mkdir "$D"
touch "$D/w1" "$D/w2" "$D/r"; chmod 444 "$D/r"; mkdir "$D/kat"
[ "$(bash "$R/lab1/08_policz_zapisywalne.sh" "$D")" = 2 ]
sprawdz "1.08 liczba plików zapisywalnych = 2"

D=$T/l1_09; mkdir "$D"
echo jeden > "$D/f1"; echo dwa > "$D/f2"; printf 'f2\nf1\n' > "$D/lista"
(cd "$D" && bash "$R/lab1/09_polacz_z_listy.sh" lista)
oczekiwany=$(printf '===== f2 =====\ndwa\n===== f1 =====\njeden')
[ "$(cat "$D/lista")" = "$oczekiwany" ]
sprawdz "1.09 kolejność według listy, wynik w pliku listy"

D=$T/l1_10; mkdir -p "$D/d1/d2"
touch "$D/a" "$D/d1/b" "$D/d1/d2/c"
wynik=$(bash "$R/lab1/10_listuj_drzewo.sh" "$D" 1)
oczekiwany=$(printf 'a\nd1\nd1/b\nd1/d2')
[ "$wynik" = "$oczekiwany" ]
sprawdz "1.10 listowanie do głębokości 1"
! bash "$R/lab1/10_listuj_drzewo.sh" "$D" abc 2>/dev/null
sprawdz "1.10 głębokość nie-liczba -> błąd"

D=$T/l1_11; mkdir "$D"
touch "$D/pusty"; echo x > "$D/pelny"; ln -s pusty "$D/link"
bash "$R/lab1/11_usun_puste.sh" "$D" "$T/raport11"
[ ! -e "$D/pusty" ] && [ -f "$D/pelny" ]
sprawdz "1.11 pusty usunięty, pełny został"
[ -L "$D/link" ]
sprawdz "1.11 dowiązanie nieruszone"
[ "$(cat "$T/raport11")" = "$D/pusty" ]
sprawdz "1.11 raport zawiera usunięty plik"

D=$T/l1_12; mkdir -p "$D/k1/sub" "$D/k2/sub"
touch "$D/k1/a" "$D/k1/b" "$D/k2/a" "$D/k2/c"
[ "$(bash "$R/lab1/12_wspolne_nazwy.sh" "$D/k1" "$D/k2")" = a ]
sprawdz "1.12 wspólna nazwa tylko 'a'"

D=$T/l1_13; mkdir -p "$D/s1" "$D/s2/glebiej"
touch "$D/top" "$D/s1/x" "$D/s2/y"
bash "$R/lab1/13_splaszcz_podkatalogi.sh" "$D"
[ -f "$D/x" ] && [ -f "$D/y" ] && [ -d "$D/glebiej" ]
sprawdz "1.13 zawartość przeniesiona"
[ ! -e "$D/s1" ] && [ ! -e "$D/s2" ]
sprawdz "1.13 podkatalogi usunięte"

D=$T/l1_14; mkdir -p "$D/k1/s" "$D/k2/c"
touch "$D/k1/a" "$D/k1/b" "$D/k1/c" "$D/k2/a" "$D/k2/s"
bash "$R/lab1/14_usun_wspolne.sh" "$D/k1" "$D/k2"
[ ! -e "$D/k1/a" ]
sprawdz "1.14 usunięty plik o wspólnej nazwie"
[ -f "$D/k1/b" ] && [ -f "$D/k1/c" ] && [ -d "$D/k1/s" ]
sprawdz "1.14 pozostałe zostały"

D=$T/l1_15; mkdir "$D"
touch -d 2000-01-01 "$D/w" "$D/r"; chmod 444 "$D/r"
bash "$R/lab1/15_dotknij_zapisywalne.sh" "$D"
[ "$D/w" -nt "$D/r" ]
sprawdz "1.15 zapisywalny dotknięty, tylko do odczytu nie"

D=$T/l1_16; mkdir -p "$D/k1" "$D/k2/pod" "$D/k3"
touch "$D/k1/prog" "$D/k2/zwykly"; chmod 755 "$D/k1/prog"
ln -s ../k1/prog "$D/k2/link"
wynik=$(bash "$R/lab1/16_bez_wykonywalnych.sh" "$D")
[ "$wynik" = "$(printf '%s\n%s' "$D/k2" "$D/k3")" ]
sprawdz "1.16 katalogi bez plików wykonywalnych: k2, k3"

echo "== Lab 2"
D=$T/l2_01; mkdir -p "$D/sub"
touch "$D/f"; ln -s f "$D/l1"; ln -s "$D/sub" "$D/l2"; ln -s "$T/zewnetrzny" "$D/l3"; ln -s nic "$D/wiszacy"
bash "$R/lab2/01_usun_linki_wewnetrzne.sh" "$D"
[ ! -L "$D/l1" ] && [ ! -L "$D/l2" ]
sprawdz "2.01 usunięte dowiązania wewnętrzne"
[ -L "$D/l3" ] && [ -L "$D/wiszacy" ]
sprawdz "2.01 zewnętrzne i wiszące zostały"

D=$T/l2_02; mkdir -p "$D/s1" "$D/s2" "$D/s3"
touch "$D/f"; ln -s ../f "$D/s1/l"; ln -s "$T/zewnetrzny" "$D/s2/l"
[ "$(bash "$R/lab2/02_podkatalogi_z_linkami.sh" "$D")" = "$D/s1" ]
sprawdz "2.02 tylko s1"

D=$T/l2_03; mkdir "$D"
touch "$D/f" "$D/g"; ln -s f "$D/l"; ln "$D/f" "$D/twardy"
bash "$R/lab2/03_czy_wskazuje.sh" "$D/l" "$D/./f" > /dev/null
sprawdz "2.03 wskazuje na f (inny zapis ścieżki)"
bash "$R/lab2/03_czy_wskazuje.sh" "$D/l" "$D/g" > /dev/null
[ $? -eq 1 ]
sprawdz "2.03 nie wskazuje na g"
bash "$R/lab2/03_czy_wskazuje.sh" "$D/l" "$D/twardy" > /dev/null
[ $? -eq 1 ]
sprawdz "2.03 dowiązanie twarde (ten sam i-węzeł) to inny obiekt"

D=$T/l2_04; mkdir "$D"
touch "$D/f"; ln -s nic "$D/wiszacy"; ln -s f "$D/dobry"
bash "$R/lab2/04_napraw_wiszace.sh" "$D"
[ "$(readlink "$D/wiszacy")" = "$(readlink -f "$D")" ]
sprawdz "2.04 wiszące wskazuje na katalog"
[ "$(readlink "$D/dobry")" = f ]
sprawdz "2.04 poprawne bez zmian"

D=$T/l2_05; mkdir "$D"
touch "$D/f"; ln -s "$D/f" "$D/bezwzgl"; ln -s "$T/zewnetrzny" "$D/zewn"
bash "$R/lab2/05_na_wzgledne.sh" "$D"
[ "$(readlink "$D/bezwzgl")" = f ] && [ -f "$D/bezwzgl" ]
sprawdz "2.05 ścieżka względna"
[ "$(readlink "$D/zewn")" = "$T/zewnetrzny" ]
sprawdz "2.05 zewnętrzne bez zmian"

D=$T/l2_06; mkdir -p "$D/zr/sub"
echo x > "$D/zr/f"; ln -s f "$D/zr/lf"; ln -s "$T/zewnetrzny" "$D/zr/lz"; ln -s sub "$D/zr/ls"
bash "$R/lab2/06_kopiuj_z_linkami.sh" "$D/zr" "$D/kopia"
[ -f "$D/kopia/f" ] && [ ! -L "$D/kopia/f" ] && [ ! -e "$D/kopia/sub" ]
sprawdz "2.06 plik skopiowany, podkatalog nie"
[ "$(readlink -f "$D/kopia/lf")" = "$(readlink -f "$D/kopia/f")" ]
sprawdz "2.06 dowiązanie wewnętrzne -> kopia"
[ "$(readlink -f "$D/kopia/lz")" = "$T/zewnetrzny" ]
sprawdz "2.06 dowiązanie zewnętrzne -> oryginał"
[ "$(readlink -f "$D/kopia/ls")" = "$(readlink -f "$D/zr/sub")" ]
sprawdz "2.06 dowiązanie do podkatalogu -> oryginał"

D=$T/l2_07; mkdir -p "$D/k1" "$D/k2/sub"
touch "$D/k2/f"; ln -s "$D/k2/f" "$D/k1/l1"; ln -s ../k2/sub "$D/k1/l2"; ln -s "$T/zewnetrzny" "$D/k1/l3"
[ "$(bash "$R/lab2/07_linki_do_drugiego.sh" "$D/k1" "$D/k2")" = "$D/k1/l1" ]
sprawdz "2.07 tylko l1"

echo "== Lab 3"
D=$T/l3_01; mkdir -p "$D/d"
touch "$D/a" "$D/b" "$D/c" "$D/d/e" "$D/f" "$D/g"
chmod 620 "$D/a" "$D/b" "$D/g"; chmod 720 "$D/c"; chmod 602 "$D/d/e"; chmod 600 "$D/f"
touch -d '3 minutes ago' "$D/a" "$D/c" "$D/d/e" "$D/f"
touch -d '10 minutes ago' "$D/g"
wynik=$(bash "$R/lab3/01_prawa_i_czas.sh" "$D" 1 | sort)
[ "$wynik" = "$(printf '%s\n%s' "$D/a" "$D/d/e")" ]
sprawdz "3.01 prawa i przedział czasu"

D=$T/l3_02; mkdir -p "$D/t1/d" "$D/t2/d" "$D/t2/b"
echo 1 > "$D/t1/a"; touch "$D/t1/b" "$D/t1/d/x" "$D/t1/d/y" "$D/t1/m"
ln -s a "$D/t1/l"
touch "$D/t2/a" "$D/t2/d/x"; ln -s gdziekolwiek "$D/t2/l"; ln -s a "$D/t2/m"
bash "$R/lab3/02_czesc_wspolna.sh" "$D/t1" "$D/t2" "$D/t3"
wynik=$(cd "$D/t3" && find . -mindepth 1 -printf '%y %P\n' | sort)
[ "$wynik" = "$(printf 'd d\nf a\nf d/x\nl l')" ]
sprawdz "3.02 część wspólna: a, d, d/x, l"
[ "$(cat "$D/t3/a")" = 1 ] && [ "$(readlink "$D/t3/l")" = a ]
sprawdz "3.02 kopia z pierwszego drzewa"

D=$T/l3_03; mkdir -p "$D/d"
touch "$D/a" "$D/c" "$D/d/e" "$D/h"; echo x > "$D/b"
chmod 460 "$D/a" "$D/b"; chmod 660 "$D/c"; chmod 402 "$D/d/e"; chmod 400 "$D/h"
wynik=$(bash "$R/lab3/03_puste_prawa.sh" "$D" | sort)
[ "$wynik" = "$(printf '%s\n%s' "$D/a" "$D/d/e")" ]
sprawdz "3.03 puste pliki z wymaganymi prawami"

D=$T/l3_04; mkdir -p "$D/zr/d"
touch "$D/zr/f" "$D/zr/d/g"
ln -s ../f "$D/zr/d/l1"; ln -s "$D/zr/d/g" "$D/zr/l2"; ln -s "$T/zewnetrzny" "$D/zr/lz"; ln -s .. "$D/zr/d/lkorzen"
bash "$R/lab3/04_kopiuj_drzewo.sh" "$D/zr" "$D/kopia"
[ -f "$D/kopia/f" ] && [ -f "$D/kopia/d/g" ]
sprawdz "3.04 pliki i katalogi skopiowane"
[ "$(readlink "$D/kopia/d/l1")" = ../f ] && [ "$(readlink "$D/kopia/l2")" = d/g ]
sprawdz "3.04 dowiązania względne"
[ "$(readlink -f "$D/kopia/l2")" = "$(readlink -f "$D/kopia/d/g")" ]
sprawdz "3.04 dowiązanie wskazuje na kopię"
[ "$(readlink "$D/kopia/d/lkorzen")" = .. ]
sprawdz "3.04 dowiązanie do korzenia drzewa"
[ ! -e "$D/kopia/lz" ] && [ ! -L "$D/kopia/lz" ]
sprawdz "3.04 dowiązanie zewnętrzne pominięte"

D=$T/l3_05; mkdir -p "$D/sub"
touch "$D/x" "$D/g" "$D/n"; chmod 700 "$D/x"; chmod 610 "$D/g"; chmod 644 "$D/n"
ln -s x "$D/lx"; ln -s g "$D/lg"; ln -s n "$D/ln"; ln -s sub "$D/ld"
wynik=$(bash "$R/lab3/05_linki_do_wykonywalnych.sh" "$D" | sort)
[ "$wynik" = "$(printf '%s\n%s' "$D/lg" "$D/lx")" ]
sprawdz "3.05 dowiązania do wykonywalnych (użytkownik lub grupa)"

D=$T/l3_06; mkdir -p "$D/t1/d" "$D/t1/fd/w" "$D/t2/d" "$D/t2/e" "$D/t2/p"
echo 1 > "$D/t1/a"; touch "$D/t1/d/x"; echo 1 > "$D/t1/dup"; echo 1 > "$D/t1/p"; ln -s a "$D/t1/l"
echo 2 > "$D/t2/b"; touch "$D/t2/d/y" "$D/t2/e/z" "$D/t2/p/q"; echo 2 > "$D/t2/fd"; echo 2 > "$D/t2/dup"
bash "$R/lab3/06_suma_drzew.sh" "$D/t1" "$D/t2" "$D/t3"
wynik=$(cd "$D/t3" && find . -mindepth 1 -printf '%y %P\n' | sort)
[ "$wynik" = "$(printf 'd d\nd e\nf a\nf b\nf d/x\nf d/y\nf dup\nf e/z\nf fd\nf p')" ]
sprawdz "3.06 suma drzew"
[ "$(cat "$D/t3/dup")" = 1 ]
sprawdz "3.06 z dwóch plików kopiowany pierwszy"

echo "== Lab 4"
D=$T/l4_01; mkdir -p "$D/a" "$D/b"
touch "$D/a/raport.txt" "$D/b/raport.tar.gz" "$D/raport" "$D/inny.txt" "$D/a/jeden.txt"
wynik=$(bash "$R/lab4/01_powtarzajace_nazwy.sh" "$D")
[ "$(echo "$wynik" | grep -c raport)" -eq 4 ]
sprawdz "4.01 grupa 'raport' z trzema ścieżkami"
[ "$(echo "$wynik" | grep -c -e inny -e jeden)" -eq 0 ]
sprawdz "4.01 nazwy niepowtarzające się pominięte"

D=$T/l4_02; mkdir -p "$D/kat.x"
touch "$D/a.b.c" "$D/.ukryty"; ln -s a.b.c "$D/l"
wynik=$(bash "$R/lab4/02_srednia_dlugosc.sh" "$D")
grep -qF "pliki regularne: pełne 6.00, bez rozszerzeń 4.00, bez ostatniego rozszerzenia 5.00" <<< "$wynik"
sprawdz "4.02 pliki regularne"
grep -qF "katalogi: pełne 5.00, bez rozszerzeń 3.00, bez ostatniego rozszerzenia 3.00" <<< "$wynik"
sprawdz "4.02 katalogi"
grep -qF "dowiązania: pełne 1.00, bez rozszerzeń 1.00, bez ostatniego rozszerzenia 1.00" <<< "$wynik"
sprawdz "4.02 dowiązania"

D=$T/l4_03; mkdir -p "$D/sub" "$D/kat.exe"
touch "$D/a.exe" "$D/b.exe.gz" "$D/sub/c.tar.exe" "$D/exe" "$D/.exe" "$D/d.exe2" "$D/e.exec"
wynik=$(bash "$R/lab4/03_rozszerzenie_exe.sh" "$D" | sort)
[ "$wynik" = "$(printf '%s\n%s\n%s' "$D/a.exe" "$D/b.exe.gz" "$D/sub/c.tar.exe")" ]
sprawdz "4.03 pliki z rozszerzeniem exe"

cat > "$T/prog.c" <<'KONIEC'
int a = 1; // komentarz
char *s = "http://x"; // drugi
char *t = "a\"//b";
// cała linia
int b = 6 / 3;
KONIEC
# printf zachowuje spacje przed usuniętym komentarzem
printf '%s\n' 'int a = 1; ' 'char *s = "http://x"; ' 'char *t = "a\"//b";' '' 'int b = 6 / 3;' > "$T/prog_ok.c"
[ "$(bash "$R/lab4/04_usun_komentarze_c.sh" "$T/prog.c")" = "$(cat "$T/prog_ok.c")" ]
sprawdz "4.04 komentarze // usunięte, łańcuchy nietknięte"

printf 'Ala ma kota. Kot ma\nAlę! Czy to\n\nprawda?  Tak' > "$T/zdania.txt"
oczekiwany=$(printf 'Ala ma kota.\nKot ma Alę!\nCzy to prawda?\nTak')
[ "$(bash "$R/lab4/05_zdania_w_liniach.sh" "$T/zdania.txt")" = "$oczekiwany" ]
sprawdz "4.05 jedno zdanie w linii"

echo 'Spotkanie 05.03.2024 i 31.12.1999, numer 123.45.67890.' > "$T/daty.txt"
[ "$(bash "$R/lab4/06_daty.sh" "$T/daty.txt")" = 'Spotkanie 24/03/05 i 99/12/31, numer 123.45.67890.' ]
sprawdz "4.06 zamiana dat"

echo "== Lab 5"
D=$T/l5_01; mkdir "$D"
touch "$D/ro" "$D/rw"; chmod 444 "$D/ro"; ln -s ro "$D/lro"; ln -s rw "$D/lrw"
python3 "$R/lab5/01_na_bezwzgledne.py" "$D" > /dev/null
[ "$(readlink "$D/lro")" = "$(readlink -f "$D/ro")" ]
sprawdz "5.01 dowiązanie do pliku bez prawa zapisu -> bezwzględne"
[ "$(readlink "$D/lrw")" = rw ]
sprawdz "5.01 dowiązanie do pliku zapisywalnego bez zmian"

D=$T/l5_02; mkdir -p "$D/sub"
touch "$D/f"; ln -s f "$D/l"; ln -s sub "$D/lsub"; ln -s "$T/zewnetrzny" "$D/lz"
python3 "$R/lab5/02_na_twarde.py" "$D" > /dev/null
[ ! -L "$D/l" ] && [ "$D/l" -ef "$D/f" ]
sprawdz "5.02 dowiązanie twarde do f"
[ -L "$D/lsub" ] && [ -L "$D/lz" ]
sprawdz "5.02 pozostałe dowiązania bez zmian"

D=$T/l5_03; mkdir "$D"
touch "$D/f"; ln -s "$D/f" "$D/l"; ln -s "$T/zewnetrzny" "$D/lz"
python3 "$R/lab5/03_na_wzgledne.py" "$D" > /dev/null
[ "$(readlink "$D/l")" = f ]
sprawdz "5.03 ścieżka względna"
[ "$(readlink "$D/lz")" = "$T/zewnetrzny" ]
sprawdz "5.03 zewnętrzne bez zmian"

echo "== Lab 6"
D=$T/l6_01; mkdir -p "$D/a/x" "$D/a/y" "$D/b/x" "$D/c/x" "$D/c/y" "$D/c/z"
ln -s ../c "$D/b/lc"
chmod a-w "$D/a" "$D/b"
wynik=$(python3 "$R/lab6/01_katalogi_bez_zapisu.py" "$D" 2)
[ "$wynik" = "$D/a" ]
sprawdz "6.01 tylko katalog a"

echo "== Lab 7"
printf 'Tekst (pierwszy) i (drugi).\nOtwarty (bez zamknięcia\nZagnieżdżone (a (b) c)\n' > "$T/nawiasy.txt"
oczekiwany=$(printf '(pierwszy)\n(drugi)\n(a (b)')
[ "$(python3 "$R/lab7/01_teksty_w_nawiasach.py" "$T/nawiasy.txt")" = "$oczekiwany" ]
sprawdz "7.01 teksty w nawiasach"

echo
if [ $BLEDY -eq 0 ]; then
    echo "Wszystkie testy przeszły."
else
    echo "Nieudanych testów: $BLEDY"
    exit 1
fi
