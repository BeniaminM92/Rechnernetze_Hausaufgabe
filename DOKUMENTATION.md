# Detaillierte Dokumentation der Skripte

Dieses Dokument erklärt alle Skripte im Projekt ausführlich: Zweck, Aufruf, Eingaben/Ausgaben sowie eine Zeilen- bzw. Block-für-Block-Erklärung.

Hinweis: Alle Skripte erwarten eine komprimierte Eingabedatei (.gz), die als CSV mit Semikolon getrennten Feldern formatiert ist. Die ersten beiden Felder sind Vorname und Nachname, die restlichen Felder sind Punktzahlen für Aufgaben (Tasks).

---

## `ausaufgabe_e.sh`

Kurz: Berechnet für jede Aufgabe den Durchschnittspunktwert (ganzzahlig).

Aufruf: `./ausaufgabe_e.sh daten.csv.gz`

Wichtige Variablen:
- `INPUTFILE` : Pfad zur übergebenen .gz-Datei (Argument $1).
- `TMPFILE` : temporäre Datei `/tmp/ha_temp.csv` zum Zwischenspeichern der entpackten Daten.
- `HEADER` : erste Zeile der Eingabedatei (Kopfzeile).
- `NUMCOLS` : Anzahl der Spalten der Kopfzeile (Semikolon-getrennt).
- `NUMTASKS` : Anzahl der Aufgaben = `NUMCOLS - 2`.
- `STUDENTS` : Anzahl der Datenzeilen (Studenten) in der temporären Datei.

Block-Erklärung:
- Prüfblock: Überprüft, ob eine Datei übergeben wurde und ob sie vorhanden/lesbar ist. Falls nicht, Abbruch mit Fehlercode 1.
- Kopfzeilenanalyse: `zcat` liest die komprimierte Datei; `head -1` nimmt die erste Zeile. Mit `tr` und `wc -l` wird die Spaltenanzahl bestimmt.
- Daten in TMP: `zcat ... | tail -n +2` schreibt alle Zeilen ohne Header in die temporäre Datei.
- Durchschnittsberechnung: Für jede Aufgabe (i von 1..NUMTASKS) wird die entsprechende Spalte (COLUMN = i+2) aus jeder Zeile extrahiert (`cut -d";" -fCOLUMN`) und aufsummiert. Abschließend wird der Durchschnitt als `SUM / STUDENTS` berechnet — Achtung: Ganzzahlige Division (Rest wird abgeschnitten).
- Aufräumen: TMP-Datei wird gelöscht.

Potentielle Probleme / Hinweise:
- Wenn `STUDENTS` 0 ist, führt die Division zu einem Fehler. Die Skripte gehen davon aus, dass mindestens eine Datenzeile existiert.
- Punkte müssen ganze Zahlen sein, sonst schlägt die Integer-Arithmetik fehl.

---

## `hausaufgabe_b.sh`

Kurz: Extrahiert Header und sortiert die restlichen Datensätze nach Nachname (Spalte 2) und Vorname (Spalte 1), Ergebnis `studierende.csv` im Skriptordner.

Aufruf: `./hausaufgabe_b.sh daten.csv.gz`

Wichtige Variablen:
- `INPUTFILE` : übergebene .gz-Datei.
- `SCRIPTDIR` : Verzeichnis, in dem das Skript liegt (Ausgabe wird dort geschrieben).

Block-Erklärung:
- Prüfblock: Datei vorhanden und lesbar?
- Header extrahieren: `zcat ... | head -1 | tr -d '\r'` entfernt mögliche Windows-Zeilenenden und schreibt den Header in `studierende.csv`.
- Sortierung: `zcat ... | tail -n +2 | sort -t";" -k2,2 -k1,1` sortiert Zeilen primär nach Spalte 2 (Nachname), sekundär nach Spalte 1 (Vorname) und hängt die Sortierung an die Ausgabedatei an.

Hinweise:
- Die Sortierung nutzt Semikolon als Feldtrenner. Bei unterschiedlichen CSV-Formaten kann das Ergebnis falsch sein.

---

## `hausaufgabe_c.sh`

Kurz: Berechnet für jede Person die Summe aller Aufgaben und schreibt `ergebnisse.csv` mit den Spalten `Firstname;Familyname;Total`.

Aufruf: `./hausaufgabe_c.sh daten.csv.gz`

Wichtige Variablen:
- `NUMTASKS`: Anzahl der Aufgaben (aus Header berechnet).
- `FIRSTNAME`, `FAMILYNAME`: Name aus den ersten beiden Feldern jeder Zeile.
- `TOTAL`: Laufende Summe der Punkte über alle Aufgaben für eine Person.

Block-Erklärung:
- Header analysieren (wie in anderen Skripten) und `ergebnisse.csv` mit Header erstellen.
- Für jede Datenzeile: Felder 1 und 2 extrahieren, dann alle restlichen Felder (3..NUMTASKS+2) aufsummieren und Ergebnis anhängen.

Hinweis:
- Die Summierung erwartet ganze Zahlen; negative oder leere Felder können zu falschen Ergebnissen führen.

---

## `hausaufgabe_d.sh`

Kurz: Wie `hausaufgabe_c.sh`, aber zusätzlich wird eine Notenstufe (`Grade`) nach vorgegebenen Punktgrenzen ergänzt und in `ergebnisse.csv` geschrieben.

Aufruf: `./hausaufgabe_d.sh daten.csv.gz`

Wichtige Variablen/Logik:
- `GRADE` wird als String gesetzt (z.B. "1,0"). Die Abgrenzungen sind in fallenden Schritten implementiert (>=95 -> 1,0; >=90 -> 1,3; ... <50 -> 5,0).

Block-Erklärung:
- Summierung identisch zu `hausaufgabe_c.sh`.
- Anschließend wird über eine Reihe von `if/elif`-Bedingungen die Note zugewiesen und zusammen mit Vorname, Nachname und Total ausgegeben.

Hinweis:
- Punktebereiche und Noten sind fest kodiert. Anpassungen der Notengrenzen sind durch Änderung der Vergleiche möglich.

---

## `hausaufgabe_f.sh`

Kurz: Bestimmt die/den Studierenden mit dem höchsten Gesamtpunktwert; gibt Namen (bei Gleichstand mehrere durch Komma getrennt) und Score aus.

Aufruf: `./hausaufgabe_f.sh daten.csv.gz`

Wichtige Variablen:
- `MAXSCORE`: aktuell größter gefundener Totalwert (initial 0).
- `NAMES`: Name-String der Bestplatzierten (bei Gleichstand werden zusätzliche Namen mit ", " angehängt).

Block-Erklärung:
- Daten werden entpackt in TMP geschrieben.
- Jede Zeile wird summiert; falls `TOTAL` > `MAXSCORE`, wird ersetzt; falls gleich, wird der Name angehängt.
- Am Ende werden `MAXSCORE` und die Liste `NAMES` ausgegeben.

Hinweis:
- Initialer `MAXSCORE=0` geht davon aus, dass Punktzahlen nicht negativ sind. Falls negative Punktzahlen existieren, müsste man bspw. mit `MAXSCORE=` (leer) und zusätzlicher Logik beginnen.

---

## `hausaufgabe_g.sh`

Kurz: Zeigt für eine bestimmte Zeilennummer (ohne Header) die Resultate einer Person an, inklusive einer einfachen Visualisierung je Task (Anzahl `#` = erreichte Punkte) und der Gesamtpunktzahl.

Aufruf: `./hausaufgabe_g.sh daten.csv.gz 5`  (zeigt die 5. Datenzeile ohne Header)

Wichtige Variablen:
- `LINENUMBER`: Nummer der gewünschten Datenzeile (1-basiert, bezieht sich auf Datei ohne Header).
- `TOTALLINES`: Anzahl an Datenzeilen in TMP; benutzt zur Validierung, dass `LINENUMBER` im Bereich liegt.

Block-Erklärung:
- Validierung: `LINENUMBER` muss gesetzt, numerisch und im gültigen Bereich sein.
- Extraktion der Zeile: `LINE` wird mit `head`/`tail` geholt.
- Für jedes Task-Feld wird `POINTS` gelesen und dann eine Zeichenkette `HASHES` mit so vielen `#`-Zeichen erzeugt wie Punkte vorhanden sind.
- Ausgabe ist eine einfache tabellarische Darstellung mit `printf`.

Hinweise:
- Wenn `POINTS` sehr groß ist (z. B. Hunderte), erzeugt das viele `#`-Zeichen und eine sehr breite Ausgabe.

---

## Allgemeine Hinweise für alle Skripte

- Die Skripte verwenden `zcat` zum Lesen komprimierter CSV-Dateien. Alternativ kann man `gunzip -c` verwenden, falls `zcat` auf dem System anders heißt.
- Temporäre Dateien werden unter `/tmp` angelegt; auf Windows-Subsystemen oder anderen Umgebungen ohne `/tmp` muss der Pfad angepasst werden.
- Die Skripte erwarten integer-Punkte; nicht-numerische Werte führen zu Fehlern in Shell-Arithmetik.
- Bei sehr großen Dateien können die einfachen `while read`-Schleifen und Subprozesse relativ langsam sein; für Performance-Optimierungen empfiehlt sich ein Tool wie `awk`.

Wenn du möchtest, kann ich die ausführliche Dokumentation noch stärker zeilenorientiert machen (jede Zeile einzeln kommentieren) oder die Skripte in robustere Varianten (z. B. `awk`-Implementierungen) umschreiben.

