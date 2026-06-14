#!/bin/bash

# Prüfe, ob eine Eingabedatei übergeben wurde und ob sie lesbar ist
if [[ ! -f "$1" ]] || [[ ! -r "$1" ]]; then
    echo "Eingabedatei kann nicht gelesen werden."
    exit 1
fi

INPUTFILE="$1"                # Pfad zur (komprimierten) Eingabedatei (.gz erwartet)
TMPFILE="/tmp/ha_temp.csv"     # temporäre Datei für entpackte Daten

# Anzahl der Aufgaben (Tasks) dynamisch aus der Kopfzeile ermitteln
HEADER=$(zcat "$INPUTFILE" | head -1)                       # erste Zeile aus der gz-Datei
NUMCOLS=$(echo "$HEADER" | tr ";" "\n" | wc -l)        # Spaltenanzahl (Semikolon-Trenner)
NUMTASKS=$((NUMCOLS - 2))                                    # erste zwei Spalten = Vorname, Nachname

# Alle Daten ohne Kopfzeile in eine temporäre Datei schreiben
zcat "$INPUTFILE" | tail -n +2 > "$TMPFILE"
STUDENTS=$(wc -l < "$TMPFILE")    # Anzahl der Datensätze (Studenten)

# Für jede Aufgabe die Gesamtsumme und daraus den Durchschnitt berechnen
for i in $(seq 1 $NUMTASKS); do
    COLUMN=$((i + 2))                # tatsächliche Spaltennummer in CSV (3..)
    SUM=0                            # Summe der Punkte für diese Aufgabe

    # Jede Zeile lesen und die Punkte der entsprechenden Spalte extrahieren
    while read line; do
        POINTS=$(echo "$line" | cut -d";" -f${COLUMN})   # Punkte aus Spalte COLUMN
        SUM=$((SUM + POINTS))                                # aufsummieren
    done < "$TMPFILE"

    AVG=$((SUM / STUDENTS))          # Durchschnitts-Berechnung
    echo "Aufgabe $i: $AVG Punkte"
done

# Aufräumen: temporäre Datei löschen
rm "$TMPFILE"