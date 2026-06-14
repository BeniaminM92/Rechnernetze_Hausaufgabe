#!/bin/bash

# Prüfe Eingabedatei
if [[ ! -f "$1" ]] || [[ ! -r "$1" ]]; then
    echo "Eingabedatei kann nicht gelesen werden."
    exit 1
fi

INPUTFILE="$1"                 # Pfad zur (komprimierten) Eingabedatei (.gz erwartet)
SCRIPTDIR=$(dirname "$0")       # Ausgabeordner = Verzeichnis dieses Skripts

# Anzahl der Tasks aus der Kopfzeile bestimmen (Semikolon-getrennt)
HEADER=$(zcat "$INPUTFILE" | head -1)
NUMCOLS=$(echo "$HEADER" | tr ";" "\n" | wc -l)
NUMTASKS=$((NUMCOLS - 2))         # erste zwei Spalten = Vorname, Nachname

echo "Firstname;Familyname;Total" > "$SCRIPTDIR/ergebnisse.csv"  # Ausgabedatei mit Header

# Jede Datenzeile verarbeiten: Vorname, Nachname und Summe aller Tasks berechnen
zcat "$INPUTFILE" | tail -n +2 | while read line; do
    FIRSTNAME=$(echo "$line" | cut -d";" -f1)   # Feld 1 = Vorname
    FAMILYNAME=$(echo "$line" | cut -d";" -f2)  # Feld 2 = Nachname

    TOTAL=0
    for i in $(seq 3 $((NUMTASKS + 2))); do
        POINTS=$(echo "$line" | cut -d";" -f${i})
        TOTAL=$((TOTAL + POINTS))                    # Laufende Summe
    done

    echo "$FIRSTNAME;$FAMILYNAME;$TOTAL" >> "$SCRIPTDIR/ergebnisse.csv"
done