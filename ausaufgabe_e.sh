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
STUDENTS=$(wc -l < "$TMPFILE")

for i in $(seq 1 $NUMTASKS); do
    COLUMN=$((i + 2))
    SUM=0

    while read line; do
        POINTS=$(echo "$line" | cut -d";" -f${COLUMN})
        SUM=$((SUM + POINTS))
    done < "$TMPFILE"

    AVG=$((SUM / STUDENTS))
    echo "Task $i: $AVG points"
done

rm "$TMPFILE"