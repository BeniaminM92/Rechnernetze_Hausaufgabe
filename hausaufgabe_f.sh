#!/bin/bash

# Eingabedatei prüfen
if [[ ! -f "$1" ]] || [[ ! -r "$1" ]]; then
    echo "Eingabedatei kann nicht gelesen werden."
    exit 1
fi

INPUTFILE="$1"

# Datei temporär entpacken
TMPFILE="/tmp/ha_temp.csv"
zcat "$INPUTFILE" | tail -n +2 > "$TMPFILE"

# Für jeden Studierenden Gesamtpunktzahl berechnen
MAXSCORE=0
NAMES=""

while read line; do
    FIRSTNAME=$(echo "$line" | cut -d";" -f1)
    FAMILYNAME=$(echo "$line" | cut -d";" -f2)

    TOTAL=0
    for i in $(seq 3 12); do
        POINTS=$(echo "$line" | cut -d";" -f${i})
        TOTAL=$((TOTAL + POINTS))
    done

    # Prüfen ob neues Maximum oder gleich
    if [[ $TOTAL -gt $MAXSCORE ]]; then
        MAXSCORE=$TOTAL
        NAMES="$FIRSTNAME $FAMILYNAME"
    elif [[ $TOTAL -eq $MAXSCORE ]]; then
        NAMES="$NAMES, $FIRSTNAME $FAMILYNAME"
    fi

done < "$TMPFILE"

echo "Highest score students with $MAXSCORE points: $NAMES"

# Temporäre Datei löschen
rm "$TMPFILE"