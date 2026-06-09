#!/bin/bash

# Eingabedatei prüfen
if [[ ! -f "$1" ]] || [[ ! -r "$1" ]]; then
    echo "Eingabedatei kann nicht gelesen werden."
    exit 1
fi

INPUTFILE="$1"
LINENUMBER=$2

# Datei temporär entpacken
TMPFILE="/tmp/ha_temp.csv"
zcat "$INPUTFILE" | tail -n +2 > "$TMPFILE"

# Anzahl der Personen-Zeilen ermitteln
TOTALLINES=$(wc -l < "$TMPFILE")

# Prüfen ob zweites Argument angegeben wurde
if [[ -z "$LINENUMBER" ]]; then
    echo "Bitte eine Zeilennummer angeben."
    rm "$TMPFILE"
    exit 1
fi

# Prüfen ob Argument eine gültige Zahl ist
if ! echo "$LINENUMBER" | grep -qE "^[0-9]+$"; then
    echo "Ungültige Zeilennummer."
    rm "$TMPFILE"
    exit 1
fi

# Prüfen ob Zeilennummer in der Datei enthalten ist
if [[ $LINENUMBER -lt 1 ]] || [[ $LINENUMBER -gt $TOTALLINES ]]; then
    echo "Zeilennummer nicht in der Eingabedatei enthalten."
    rm "$TMPFILE"
    exit 1
fi

# Zeile einlesen
LINE=$(head -n "$LINENUMBER" "$TMPFILE" | tail -1)

FIRSTNAME=$(echo "$LINE" | cut -d";" -f1)
FAMILYNAME=$(echo "$LINE" | cut -d";" -f2)

# Gesamtpunkte berechnen
TOTAL=0
for i in $(seq 3 12); do
    POINTS=$(echo "$LINE" | cut -d";" -f${i})
    TOTAL=$((TOTAL + POINTS))
done

# Ausgabe
echo "Result for $FIRSTNAME $FAMILYNAME:"
echo "+---------+----------+"

for i in $(seq 1 10); do
    COLUMN=$((i + 2))
    POINTS=$(echo "$LINE" | cut -d";" -f${COLUMN})

    # Hashes generieren
    HASHES=""
    for j in $(seq 1 $POINTS); do
        HASHES="${HASHES}#"
    done

    # Zeile formatiert ausgeben
    printf "| %-7s |%-10s|\n" "Task $i" "$HASHES"
done

echo "+---------+----------+"
printf "| %-7s | %8s |\n" "Total" "$TOTAL"
echo "+---------+----------+"

# Temporäre Datei löschen
rm "$TMPFILE"