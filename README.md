# 🐧 Skrypty systemowe Linux

![Bash](https://img.shields.io/badge/Bash-35_skryptów-4EAA25?logo=gnubash&logoColor=white)
![Python](https://img.shields.io/badge/Python-5_skryptów-3776AB?logo=python&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Ubuntu_24.04-2496ED?logo=docker&logoColor=white)
![ShellCheck](https://img.shields.io/badge/ShellCheck-bez_uwag-success)

Rozwiązania **40 zadań** z laboratorium *Systemów Operacyjnych*: skrypty do pracy z plikami,
prawami dostępu, dowiązaniami i drzewami katalogów oraz do przetwarzania tekstu.
Każdy skrypt jest przetestowany w kontenerze Dockera i uruchamiany jako zwykły użytkownik, nie root.

> Założenie projektu: **kod ma być prosty i czytelny.** Bez sztuczek i bez jednolinijkowców,
> których nie da się wytłumaczyć. Każdy skrypt da się przeczytać od góry do dołu i obronić
> przed prowadzącym.

---

## ✨ W skrócie

|  |  |
|---|---|
| 📁 **Pliki i prawa dostępu** | sprawdzanie praw odczytu, zapisu i wykonywania; różnice między zwykłym użytkownikiem a rootem |
| 🔗 **Dowiązania** | symboliczne i twarde, ścieżki kanoniczne, względne i bezwzględne |
| 🌳 **Drzewa katalogów** | przeglądanie drzew narzędziem `find`, filtrowanie po typie, prawach i czasie modyfikacji |
| 🔀 **Potoki i awk** | przekazywanie wyników `find` do `awk`, grupowanie i liczenie danych bez plików tymczasowych |
| 🔎 **Wyrażenia regularne** | w awk i w Pythonie (moduł `re`) |
| 🐍 **Python** | moduł `os`: listowanie katalogów, przechodzenie drzew, tworzenie dowiązań, sprawdzanie praw |
| 🐳 **Docker** | powtarzalne środowisko na Ubuntu 24.04, niezależne od systemu na komputerze |
| ✅ **Testy** | 72 automatyczne sprawdzenia i statyczna analiza wszystkich skryptów Bash (ShellCheck) |

---

## 🐳 Środowisko

Cały projekt działa w kontenerze, więc na komputerze potrzebny jest tylko Docker.

- **Dockerfile** buduje obraz na Ubuntu 24.04 z Bashem, podstawowymi narzędziami systemowymi,
  `gawk`, Pythonem 3 i ShellCheckiem.
- **docker-compose.yml** montuje repozytorium w kontenerze, więc skrypty z dysku są od razu
  widoczne w środku.
- **Makefile** ma trzy cele: zbudowanie obrazu, otwarcie powłoki w kontenerze i uruchomienie
  wszystkich testów.

Kontener działa jako **zwykły użytkownik, nie root**. Root ignoruje prawa dostępu: dla niego
sprawdzenie „czy mogę zapisać ten plik” daje prawie zawsze odpowiedź „tak”. Połowa zadań dotyczy
uprawnień, więc pod rootem testy pokazywałyby nieprawdziwe wyniki.

## ✅ Testy

Skrypt testowy w katalogu `testy/` dla każdego zadania:

1. tworzy w katalogu tymczasowym małe dane testowe (pliki z różnymi prawami, dowiązania, podkatalogi),
2. uruchamia na nich skrypt,
3. sprawdza efekt i wypisuje `ok` albo `FAIL`,
4. na koniec sprząta katalog tymczasowy i podaje liczbę nieudanych testów.

Testy sprawdzają też przypadki, które łatwo przeoczyć: ostatnią linię pliku bez znaku nowej linii,
dowiązania wiszące, dowiązania twarde z tym samym numerem i-węzła oraz `//` wewnątrz łańcucha w C.
Przed testami ShellCheck analizuje wszystkie skrypty Bash i nie zgłasza żadnych uwag.

---

## 💡 Wybrane rozwiązania

**Listowanie drzewa katalogów bez `find`** (Lab 1, zadanie 10)
W tym laboratorium nie wolno było używać `find`, a w skryptach nie używam funkcji. Skrypt wypisuje
zawartość katalogu, a dla każdego podkatalogu uruchamia sam siebie z głębokością mniejszą o jeden
i z dopisanym przedrostkiem ścieżki. Dzięki temu wynik zawiera ścieżki względne, a rekurencja kończy
się na zadanym poziomie.

**Czy dowiązanie wskazuje na dany obiekt?** (Lab 2, zadanie 3)
Porównanie numerów i-węzłów nie wystarcza: dowiązanie twarde ma ten sam numer, a jest innym wpisem
w systemie plików. Skrypt zamienia obie ścieżki na kanoniczne (pełne, z rozwiniętymi dowiązaniami
i bez `..` ani `.`) i porównuje je jako tekst. Wynik zwraca też kodem wyjścia, więc można go użyć
w innym skrypcie.

**Kopiowanie drzewa z dowiązaniami** (Lab 3, zadanie 4)
Skrypt przechodzi drzewo i odtwarza katalogi oraz pliki w nowym miejscu. Dla każdego dowiązania
sprawdza, czy jego cel leży wewnątrz kopiowanego drzewa. Jeśli tak, tworzy w kopii dowiązanie
względne, które wskazuje na skopiowany obiekt, a nie na oryginał. Dowiązania wskazujące na zewnątrz
pomija.

**Suma dwóch drzew** (Lab 3, zadanie 6)
Najpierw kopiowane jest pierwsze drzewo, potem z drugiego dodawane jest tylko to, czego jeszcze
brakuje. Katalogi o tej samej ścieżce łączą się w jeden. Gdy w jednym drzewie jest plik, a w drugim
katalog o tej samej nazwie, zostaje plik. Obiekt trafia do wyniku tylko wtedy, gdy jego katalog
nadrzędny już tam jest; ten jeden warunek wystarcza, żeby pominąć całą zawartość odrzuconego katalogu.

**Usuwanie komentarzy `//` z programu w C** (Lab 4, zadanie 4)
Jedno wyrażenie regularne w awk dopasowuje początek linii aż do pierwszego `//` leżącego poza
łańcuchem znaków. Łańcuchy (także z `\"` w środku) są dopasowywane w całości, więc adres typu
`"http://..."` zostaje nietknięty.

**Jedno zdanie w jednej linii** (Lab 4, zadanie 5)
Zamiast czytać plik linia po linii, awk dzieli tekst na rekordy w miejscach znaków `.`, `!` i `?`.
Każdy rekord to jedno zdanie: skrypt zamienia w nim znaki nowej linii i wielokrotne spacje na
pojedynczą spację, a potem wypisuje zdanie razem ze znakiem, który je kończył.

**Teksty w nawiasach** (Lab 7)
Jedno wyrażenie regularne znajduje nawias otwierający, dowolne znaki oprócz nawiasu zamykającego
i nowej linii, a potem nawias zamykający. Nawiasy niezamknięte w tej samej linii są pomijane, a `(`
w środku traktowany jest jak zwykły znak, zgodnie z treścią zadania.

---

## 📂 Struktura

```
lab1/   proste skrypty systemowe       – bez find, grep i awk
lab2/   dowiązania symboliczne         – ścieżki kanoniczne, bez find, grep i awk
lab3/   drzewa katalogów               – find
lab4/   przetwarzanie potokowe         – find i awk, wyrażenia regularne
lab5/   Python: jeden katalog          – os.listdir
lab6/   Python: drzewo katalogów       – os.walk
lab7/   Python: wyrażenia regularne    – re
testy/  testy automatyczne
```

Każde laboratorium miało własne zasady prowadzącego, np. w Lab 1–2 nie wolno używać `find`, `grep`
ani `awk`, a w Lab 4 dane trzeba przetwarzać potokowo, bez plików tymczasowych. Wszystkie skrypty
tych zasad przestrzegają. Każdy skrypt sprawdza też, czy dostał poprawne argumenty, i w razie błędu
wypisuje czytelny komunikat.

---

## 📋 Lista skryptów

<details open>
<summary><b>Lab 1 – proste skrypty systemowe</b> (16)</summary>

| Skrypt | Co robi |
|---|---|
| `01_polacz_pliki` | łączy w jeden wszystkie pliki z katalogu o podanym rozszerzeniu; każdy poprzedza nagłówek z nazwą |
| `02_przenies_wykonywalne` | przenosi pliki z prawem wykonywania do innego katalogu; reszty nie rusza |
| `03_dodaj_old` | kasuje pliki `.old`, a potem plikom z prawem odczytu i zapisu dopisuje `.old` do nazwy |
| `04_utworz_z_listy` | tworzy puste pliki bez prawa zapisu według listy nazw; istniejących nie nadpisuje |
| `05_usun_niewykonywalne` | kasuje wszystkie pliki poza wykonywalnymi |
| `06_numeruj_wykonywalne` | dopisuje do nazw plików wykonywalnych kolejne numery, od najmniejszego pliku |
| `07_porownaj_z_lista` | porównuje katalog z listą: wypisuje pliki brakujące i pliki spoza listy |
| `08_policz_zapisywalne` | liczy pliki, do których mamy prawo zapisu |
| `09_polacz_z_listy` | łączy pliki dokładnie w kolejności listy; wynik zastępuje plik z listą |
| `10_listuj_drzewo` | listuje katalog z podkatalogami (ścieżki względne) do zadanej głębokości |
| `11_usun_puste` | kasuje puste pliki (bez dowiązań symbolicznych) i zapisuje listę usuniętych |
| `12_wspolne_nazwy` | wypisuje nazwy plików, które występują w obu katalogach, pomijając podkatalogi |
| `13_splaszcz_podkatalogi` | przenosi zawartość podkatalogów piętro wyżej i usuwa puste już podkatalogi |
| `14_usun_wspolne` | usuwa z pierwszego katalogu pliki o nazwach występujących w drugim |
| `15_dotknij_zapisywalne` | ustawia bieżący czas modyfikacji plikom, do których mamy prawo zapisu |
| `16_bez_wykonywalnych` | wypisuje podkatalogi, w których nie ma żadnego pliku wykonywalnego |
</details>

<details>
<summary><b>Lab 2 – dowiązania symboliczne</b> (7)</summary>

| Skrypt | Co robi |
|---|---|
| `01_usun_linki_wewnetrzne` | usuwa dowiązania wskazujące na obiekty w tym samym katalogu |
| `02_podkatalogi_z_linkami` | wypisuje podkatalogi zawierające dowiązania do obiektów z katalogu nadrzędnego |
| `03_czy_wskazuje` | sprawdza po ścieżkach kanonicznych, czy dowiązanie wskazuje na podany obiekt |
| `04_napraw_wiszace` | zastępuje dowiązania wskazujące donikąd dowiązaniami do samego katalogu |
| `05_na_wzgledne` | zamienia dowiązania do obiektów z tego samego katalogu na dowiązania względne |
| `06_kopiuj_z_linkami` | kopiuje katalog; dowiązania wewnętrzne wskazują w kopii na kopie, zewnętrzne na oryginały |
| `07_linki_do_drugiego` | wypisuje dowiązania wskazujące na pliki regularne w drugim katalogu |
</details>

<details>
<summary><b>Lab 3 – drzewa katalogów</b> (6)</summary>

| Skrypt | Co robi |
|---|---|
| `01_prawa_i_czas` | szuka plików bez prawa wykonania dla właściciela, z prawem zapisu dla innych, zmienionych w zadanym przedziale czasu |
| `02_czesc_wspolna` | tworzy trzecie drzewo z obiektów o tej samej ścieżce i tym samym typie w obu drzewach |
| `03_puste_prawa` | szuka pustych plików, których właściciel nie może zapisać ani wykonać, ale inni mogą zapisać |
| `04_kopiuj_drzewo` | kopiuje drzewo; dowiązania wewnętrzne odtwarza jako względne, zewnętrzne pomija |
| `05_linki_do_wykonywalnych` | szuka dowiązań do plików, które może wykonać użytkownik albo grupa pliku |
| `06_suma_drzew` | tworzy drzewo zawierające pliki i katalogi z obu drzew, łącząc wspólne katalogi |
</details>

<details>
<summary><b>Lab 4 – przetwarzanie potokowe</b> (6)</summary>

| Skrypt | Co robi |
|---|---|
| `01_powtarzajace_nazwy` | grupuje pliki o tej samej nazwie (bez rozszerzeń) i wypisuje ścieżki każdej grupy |
| `02_srednia_dlugosc` | liczy średnią długość nazw osobno dla plików, katalogów i dowiązań, na trzy sposoby |
| `03_rozszerzenie_exe` | szuka plików, które mają `exe` wśród rozszerzeń (także np. `program.exe.gz`) |
| `04_usun_komentarze_c` | usuwa komentarze `//` z programu w C, nie ruszając łańcuchów znaków |
| `05_zdania_w_liniach` | wypisuje tekst tak, że każde zdanie zajmuje dokładnie jedną linię |
| `06_daty` | zamienia daty `dd.mm.rrrr` na `rr/mm/dd`, nie zmieniając pliku źródłowego |
</details>

<details>
<summary><b>Lab 5–7 – Python</b> (5)</summary>

| Skrypt | Co robi |
|---|---|
| `lab5/01_na_bezwzgledne` | dowiązania do plików bez prawa zapisu przerabia na dowiązania ze ścieżką bezwzględną |
| `lab5/02_na_twarde` | dowiązania symboliczne do plików z tego samego katalogu zamienia na twarde |
| `lab5/03_na_wzgledne` | dowiązania do plików z tego samego katalogu przerabia na względne |
| `lab6/01_katalogi_bez_zapisu` | szuka w drzewie katalogów bez prawa zapisu, które mają co najmniej N podkatalogów |
| `lab7/01_teksty_w_nawiasach` | wypisuje teksty w nawiasach okrągłych zamykanych w tej samej linii |
</details>

---

## 🧠 Czego się nauczyłem

- **`if` w Bashu sprawdza kod wyjścia polecenia, a nie „warunek”.** Nawias kwadratowy to zwykłe polecenie `test`.
- **Ścieżki trzeba porównywać w postaci kanonicznej.** `a/../b/plik` i `b/plik` to ten sam plik,
  a dwa dowiązania twarde to dwie różne ścieżki z tym samym numerem i-węzła.
- **Dowiązanie względne liczy się od katalogu, w którym leży dowiązanie**, a nie od katalogu bieżącego.
- **`find` nie „szuka”, tylko wylicza wyrażenie logiczne** dla każdego obiektu, a efekty dają akcje,
  np. wypisanie ścieżki.
- **Przełączenie `find` w tryb podążania za dowiązaniami zmienia znaczenie testów**, więc do
  sprawdzania celu dowiązania służy osobny test.
- **Potok jest lepszy niż pętla po wynikach:** nie ogranicza ilości danych i nie potrzebuje plików tymczasowych.
- **Root i zwykły użytkownik to dwa różne światy.** Uprawnienia trzeba testować bez roota.

---

## 📝 Założenia

Treść części zadań była niejednoznaczna. Moje interpretacje są poniżej.

<details>
<summary>Rozwiń założenia</summary>

**Ogólne**
- „Plik” w zadaniach na jednym katalogu to wpis bezpośrednio w nim, bez plików ukrytych.
- Wynik jest wypisywany na ekran, chyba że zadanie każe zapisać go w pliku.
- Pomijam przypadki brzegowe, które mocno komplikowałyby kod (nazwy plików ze znakiem nowej linii,
  katalog wynikowy wewnątrz źródłowego itp.).

**Lab 1**
- 01: połączony wynik trafia na ekran, a nagłówek to nazwa pliku.
- 06: w treści brakuje postaci dopisywanego członu; przyjąłem kropkę i numer, od najmniejszego pliku.
- 09: ścieżki na liście są względem katalogu bieżącego; plik z listą zostaje zastąpiony wynikiem.
- 10: głębokość 0 to sama zawartość katalogu, 1 to dodatkowo zawartość podkatalogów itd.
- 12: treść zadania była sklejona z zadaniem 16; rozwiązałem część „nazwy plików występujące w obu
  katalogach, z pominięciem podkatalogów”.
- 13: przy konflikcie nazw plik nie jest nadpisywany, a podkatalog zostaje i skrypt zgłasza błąd.
- 16: liczą się tylko pliki regularne z prawem wykonania leżące bezpośrednio w podkatalogu.
  Podpodkatalogi (też mają to prawo) i dowiązania do plików wykonywalnych się nie liczą.

**Lab 2**
- „Obiekt w katalogu” to obiekt, którego ścieżka kanoniczna leży bezpośrednio w tym katalogu.
  Dowiązania wiszące nie wskazują na żaden obiekt.
- 03: oba argumenty są zamieniane na ścieżki kanoniczne. Dwa dowiązania twarde to dwie różne ścieżki,
  więc odpowiedź brzmi „nie”, choć numer i-węzła jest ten sam.
- 04: nowe dowiązanie wskazuje na katalog ścieżką bezwzględną.
- 06: katalog docelowy nie może istnieć. Dowiązanie do podkatalogu wskazuje w kopii na oryginał,
  bo podkatalogi nie są kopiowane.

**Lab 3** (w treści zadanie 2 było rozbite na dwa punkty, więc skrypty mają numery 01–06)
- 01: „nie wcześniej niż 5 minut temu i nie później niż N minut temu” rozumiem dosłownie: wiek pliku
  mieści się między N a 5 minutami, więc N musi być z zakresu 0–5.
- 02: porównywane typy to plik regularny, katalog i dowiązanie; kopiowany jest obiekt z pierwszego
  drzewa, a dowiązanie kopiowane jest jako dowiązanie.
- 04: dowiązanie „do wnętrza drzewa” to takie, którego ścieżka kanoniczna leży w drzewie (także sam korzeń).
- 05: „wykonywalny przez efektywnego użytkownika” oznacza, że użytkownik uruchamiający skrypt może
  wykonać plik docelowy; „przez właściciela grupowego”, że plik docelowy ma prawo wykonania dla grupy.
- 06: w konflikcie plik/katalog wygrywa plik, niezależnie od tego, w którym drzewie się znajduje.

**Lab 4**
- 01: brane są pod uwagę pliki regularne; „nazwa bez rozszerzeń” to część do pierwszej kropki
  (kropka na początku nazwy nie jest rozszerzeniem). Kolejność grup nie jest określona.
- 02: korzeń drzewa nie jest liczony; wypisywane są tylko typy, które występują.
- 03: rozszerzenie musi brzmieć dokładnie `exe`: `a.exe`, `a.exe.gz` i `a.tar.exe` tak; `a.exe2` i `.exe` nie.
- 04: łańcuchy z cudzysłowem w środku są obsługiwane; pominięte są stała znakowa z cudzysłowem
  i `//` wewnątrz komentarza blokowego.
- 05: koniec zdania to ciąg znaków `.`, `!` lub `?`. Skróty typu „np.” też kończą zdanie, bo bez
  słownika skrótów nie da się tego rozstrzygnąć.
- 06: z roku zostają dwie ostatnie cyfry; zakresy dnia i miesiąca nie są sprawdzane.

**Lab 5–7**
- 5.01: ścieżką bezwzględną jest ścieżka kanoniczna pliku docelowego.
- 6.01: dowiązania do katalogów nie są liczone jako podkatalogi. Katalogów bez prawa odczytu nie da
  się przejrzeć, więc nie są brane pod uwagę.
- 7.01: dopasowania są wypisywane razem z nawiasami, każde w osobnej linii.
</details>

---

<sub>Projekt powstał w ramach laboratorium z Systemów Operacyjnych. Treści zadań pochodzą
od prowadzącego, a rozwiązania, środowisko i testy są moje.</sub>
