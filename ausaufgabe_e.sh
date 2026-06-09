#!/bin/bash

# Eingabedatei prüfen
if [[ ! -f "$1" ]] || [[ ! -r "$1" ]]; then
    echo "Eingabedatei kann nicht gelesen werden."
    exit 1
fi

INPUTFILE="$1"

# Anzahl der Studierenden ermitteln (alle Zeilen ohne Kopfzeile)
STUDENTS=$(zcat "$INPUTFILE" | tail -n +2 | wc -l)

# Für jeden Task (Spalten 3-12) Durchschnitt berechnen
for i in $(seq 1 10); do
    COLUMN=$((i + 2))
    
    # Summe aller Punkte für diesen Task
    SUM=0
    while read line; do
        POINTS=$(echo "$line" | cut -d";" -f${COLUMN})
        SUM=$((SUM + POINTS))
    done < <(zcat "$INPUTFILE" | tail -n +2)

    # Durchschnitt berechnen (ganzzahlige Division)
    AVG=$((SUM / STUDENTS))

    echo "Task $i: $AVG points"
done