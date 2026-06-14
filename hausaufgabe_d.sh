#!/bin/bash

# Prüfe Eingabedatei
if [[ ! -f "$1" ]] || [[ ! -r "$1" ]]; then
    echo "Eingabedatei kann nicht gelesen werden."
    exit 1
fi

INPUTFILE="$1"                 # Pfad zur (komprimierten) Eingabedatei (.gz erwartet)
SCRIPTDIR=$(dirname "$0")       # Ausgabeort = Verzeichnis dieses Skripts

# Anzahl der Tasks aus Kopfzeile ermitteln
HEADER=$(zcat "$INPUTFILE" | head -1)
NUMCOLS=$(echo "$HEADER" | tr ";" "\n" | wc -l)
NUMTASKS=$((NUMCOLS - 2))         # zwei erste Spalten = Namen

echo "Vorname;Nachname;Gesamtpunkte;Note" > "$SCRIPTDIR/ergebnisse.csv"  # Ausgabedatei mit Noten

# Datenzeilen verarbeiten: Namen extrahieren, Total berechnen und Note zuordnen
zcat "$INPUTFILE" | tail -n +2 | while read line; do
    FIRSTNAME=$(echo "$line" | cut -d";" -f1)   # Vorname
    FAMILYNAME=$(echo "$line" | cut -d";" -f2)  # Nachname

    TOTAL=0
    for i in $(seq 3 $((NUMTASKS + 2))); do
        POINTS=$(echo "$line" | cut -d";" -f${i})
        TOTAL=$((TOTAL + POINTS))                    # Gesamtpunkte
    done

    # Noten (Punkte -> Note als String)
    if [[ $TOTAL -ge 95 ]]; then GRADE="1,0"
    elif [[ $TOTAL -ge 90 ]]; then GRADE="1,3"
    elif [[ $TOTAL -ge 85 ]]; then GRADE="1,7"
    elif [[ $TOTAL -ge 80 ]]; then GRADE="2,0"
    elif [[ $TOTAL -ge 75 ]]; then GRADE="2,3"
    elif [[ $TOTAL -ge 70 ]]; then GRADE="2,7"
    elif [[ $TOTAL -ge 65 ]]; then GRADE="3,0"
    elif [[ $TOTAL -ge 60 ]]; then GRADE="3,3"
    elif [[ $TOTAL -ge 55 ]]; then GRADE="3,7"
    elif [[ $TOTAL -ge 50 ]]; then GRADE="4,0"
    else GRADE="5,0"
    fi

    echo "$FIRSTNAME;$FAMILYNAME;$TOTAL;$GRADE" >> "$SCRIPTDIR/ergebnisse.csv"
done