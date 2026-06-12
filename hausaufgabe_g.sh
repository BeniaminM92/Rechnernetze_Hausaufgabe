#!/bin/bash

if [[ ! -f "$1" ]] || [[ ! -r "$1" ]]; then
    echo "Eingabedatei kann nicht gelesen werden."
    exit 1
fi

INPUTFILE="$1"
LINENUMBER=$2
TMPFILE="/tmp/ha_temp.csv"

# Anzahl Tasks dynamisch ermitteln
HEADER=$(zcat "$INPUTFILE" | head -1)
NUMCOLS=$(echo "$HEADER" | tr ";" "\n" | wc -l)
NUMTASKS=$((NUMCOLS - 2))

zcat "$INPUTFILE" | tail -n +2 > "$TMPFILE"
TOTALLINES=$(wc -l < "$TMPFILE")

if [[ -z "$LINENUMBER" ]]; then
    echo "Bitte eine Zeilennummer angeben."
    rm "$TMPFILE"
    exit 1
fi

if ! echo "$LINENUMBER" | grep -qE "^[0-9]+$"; then
    echo "Ungültige Zeilennummer."
    rm "$TMPFILE"
    exit 1
fi

if [[ $LINENUMBER -lt 1 ]] || [[ $LINENUMBER -gt $TOTALLINES ]]; then
    echo "Zeilennummer nicht in der Eingabedatei enthalten."
    rm "$TMPFILE"
    exit 1
fi

LINE=$(head -n "$LINENUMBER" "$TMPFILE" | tail -1)

FIRSTNAME=$(echo "$LINE" | cut -d";" -f1)
FAMILYNAME=$(echo "$LINE" | cut -d";" -f2)

TOTAL=0
for i in $(seq 3 $((NUMTASKS + 2))); do
    POINTS=$(echo "$LINE" | cut -d";" -f${i})
    TOTAL=$((TOTAL + POINTS))
done

echo "Result for $FIRSTNAME $FAMILYNAME:"
echo "+---------+----------+"

for i in $(seq 1 $NUMTASKS); do
    COLUMN=$((i + 2))
    POINTS=$(echo "$LINE" | cut -d";" -f${COLUMN})

    HASHES=""
    for j in $(seq 1 $POINTS); do
        HASHES="${HASHES}#"
    done

    printf "| %-7s |%-10s|\n" "Task $i" "$HASHES"
done

echo "+---------+----------+"
printf "| %-7s | %8s |\n" "Total" "$TOTAL"
echo "+---------+----------+"

rm "$TMPFILE"