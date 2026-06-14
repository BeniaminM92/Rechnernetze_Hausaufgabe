#!/bin/bash

# Prüfe Eingabedatei und Lesbarkeit
if [[ ! -f "$1" ]] || [[ ! -r "$1" ]]; then
    echo "Eingabedatei kann nicht gelesen werden."
    exit 1
fi

INPUTFILE="$1"              # Pfad zur (komprimierten) Eingabedatei (.gz erwartet)
LINENUMBER=$2                 # gewünschte Datenzeile (1-basiert, ohne Header)
TMPFILE="/tmp/ha_temp.csv"   # temporäre Datei für Daten

# Anzahl Tasks aus Kopfzeile ermitteln
HEADER=$(zcat "$INPUTFILE" | head -1)
NUMCOLS=$(echo "$HEADER" | tr ";" "\n" | wc -l)
NUMTASKS=$((NUMCOLS - 2))      # Anzahl Aufgaben

zcat "$INPUTFILE" | tail -n +2 > "$TMPFILE"   # Daten (ohne Header) in TMP
TOTALLINES=$(wc -l < "$TMPFILE")               # verfügbare Datenzeilen

# Eingabevalidierung: LINENUMBER vorhanden, numerisch und im Bereich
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

# Die angeforderte Zeile extrahieren
LINE=$(head -n "$LINENUMBER" "$TMPFILE" | tail -1)

FIRSTNAME=$(echo "$LINE" | cut -d";" -f1)   # Vorname aus Feld 1
FAMILYNAME=$(echo "$LINE" | cut -d";" -f2)  # Nachname aus Feld 2

# Gesamtpunkte berechnen
TOTAL=0
for i in $(seq 3 $((NUMTASKS + 2))); do
    POINTS=$(echo "$LINE" | cut -d";" -f${i})
    TOTAL=$((TOTAL + POINTS))
done

echo "Ergebnis für $FIRSTNAME $FAMILYNAME:"
echo "+---------+----------+"

# Für jede Aufgabe eine Visualisierung mit "#"-Zeichen ausgeben
for i in $(seq 1 $NUMTASKS); do
    COLUMN=$((i + 2))
    POINTS=$(echo "$LINE" | cut -d";" -f${COLUMN})

    HASHES=""
    for j in $(seq 1 $POINTS); do
        HASHES="${HASHES}#"
    done

    printf "| %-7s |%-10s|\n" "Aufgabe $i" "$HASHES"
done

echo "+---------+----------+"
printf "| %-7s | %8s |\n" "Gesamt" "$TOTAL"
echo "+---------+----------+"

rm "$TMPFILE"   # temporäre Datei entfernen
