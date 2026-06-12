#!/bin/bash

if [[ ! -f "$1" ]] || [[ ! -r "$1" ]]; then
    echo "Eingabedatei kann nicht gelesen werden."
    exit 1
fi

INPUTFILE="$1"
TMPFILE="/tmp/ha_temp.csv"

# Anzahl Tasks dynamisch ermitteln
HEADER=$(zcat "$INPUTFILE" | head -1)
NUMCOLS=$(echo "$HEADER" | tr ";" "\n" | wc -l)
NUMTASKS=$((NUMCOLS - 2))

zcat "$INPUTFILE" | tail -n +2 > "$TMPFILE"

MAXSCORE=0
NAMES=""

while read line; do
    FIRSTNAME=$(echo "$line" | cut -d";" -f1)
    FAMILYNAME=$(echo "$line" | cut -d";" -f2)

    TOTAL=0
    for i in $(seq 3 $((NUMTASKS + 2))); do
        POINTS=$(echo "$line" | cut -d";" -f${i})
        TOTAL=$((TOTAL + POINTS))
    done

    if [[ $TOTAL -gt $MAXSCORE ]]; then
        MAXSCORE=$TOTAL
        NAMES="$FIRSTNAME $FAMILYNAME"
    elif [[ $TOTAL -eq $MAXSCORE ]]; then
        NAMES="$NAMES, $FIRSTNAME $FAMILYNAME"
    fi

done < "$TMPFILE"

echo "Highest score students with $MAXSCORE points: $NAMES"
rm "$TMPFILE"