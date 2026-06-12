#!/bin/bash

if [[ ! -f "$1" ]] || [[ ! -r "$1" ]]; then
    echo "Eingabedatei kann nicht gelesen werden."
    exit 1
fi

INPUTFILE="$1"
SCRIPTDIR=$(dirname "$0")

# Anzahl Tasks dynamisch ermitteln
HEADER=$(zcat "$INPUTFILE" | head -1)
NUMCOLS=$(echo "$HEADER" | tr ";" "\n" | wc -l)
NUMTASKS=$((NUMCOLS - 2))

echo "Firstname;Familyname;Total" > "$SCRIPTDIR/ergebnisse.csv"

zcat "$INPUTFILE" | tail -n +2 | while read line; do
    FIRSTNAME=$(echo "$line" | cut -d";" -f1)
    FAMILYNAME=$(echo "$line" | cut -d";" -f2)

    TOTAL=0
    for i in $(seq 3 $((NUMTASKS + 2))); do
        POINTS=$(echo "$line" | cut -d";" -f${i})
        TOTAL=$((TOTAL + POINTS))
    done

    echo "$FIRSTNAME;$FAMILYNAME;$TOTAL" >> "$SCRIPTDIR/ergebnisse.csv"
done