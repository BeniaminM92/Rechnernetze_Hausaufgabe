#!/bin/bash

# Eingabedatei prüfen
if [[ ! -f "$1" ]] || [[ ! -r "$1" ]]; then
    echo "Eingabedatei kann nicht gelesen werden."
    exit 1
fi

INPUTFILE="$1"
SCRIPTDIR=$(dirname "$0")

# Kopfzeile schreiben
echo "Firstname;Familyname;Total" > "$SCRIPTDIR/ergebnisse.csv"

# Zeilenweise einlesen, Kopfzeile überspringen
zcat "$INPUTFILE" | tail -n +2 | while read line; do
    # Spalten per cut extrahieren
    FIRSTNAME=$(echo "$line" | cut -d";" -f1)
    FAMILYNAME=$(echo "$line" | cut -d";" -f2)

    # Task 1-10 sind Spalten 3-12
    TOTAL=0
    for i in $(seq 3 12); do
        POINTS=$(echo "$line" | cut -d";" -f${i})
        TOTAL=$((TOTAL + POINTS))
    done

    echo "$FIRSTNAME;$FAMILYNAME;$TOTAL" >> "$SCRIPTDIR/ergebnisse.csv"
done