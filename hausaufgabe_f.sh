#!/bin/bash

# Prüfe Eingabedatei
if [[ ! -f "$1" ]] || [[ ! -r "$1" ]]; then
    echo "Eingabedatei kann nicht gelesen werden."
    exit 1
fi

INPUTFILE="$1"                # Pfad zur (komprimierten) Eingabedatei (.gz erwartet)
TMPFILE="/tmp/ha_temp.csv"    # temporäre Datei für die entpackten Daten

# Anzahl Tasks dynamisch aus Kopfzeile ermitteln
HEADER=$(zcat "$INPUTFILE" | head -1)
NUMCOLS=$(echo "$HEADER" | tr ";" "\n" | wc -l)
NUMTASKS=$((NUMCOLS - 2))

zcat "$INPUTFILE" | tail -n +2 > "$TMPFILE"   # Daten ohne Header in temporäre Datei

MAXSCORE=0    # bisher höchster erzielter Punktwert
NAMES=""     # Namen der Studierenden mit MAXSCORE

while read line; do
    FIRSTNAME=$(echo "$line" | cut -d";" -f1)   # Vorname
    FAMILYNAME=$(echo "$line" | cut -d";" -f2)  # Nachname

    TOTAL=0
    for i in $(seq 3 $((NUMTASKS + 2))); do
        POINTS=$(echo "$line" | cut -d";" -f${i})
        TOTAL=$((TOTAL + POINTS))                    # Gesamte Punkte dieses Studenten
    done

    # Falls neuer Maximalwert: ersetzen, falls Gleichstand anhängen
    if [[ $TOTAL -gt $MAXSCORE ]]; then
        MAXSCORE=$TOTAL
        NAMES="$FIRSTNAME $FAMILYNAME"
    elif [[ $TOTAL -eq $MAXSCORE ]]; then
        NAMES="$NAMES, $FIRSTNAME $FAMILYNAME"
    fi

done < "$TMPFILE"

echo "Student mit höchster Punktzahl: $MAXSCORE Punkte: $NAMES"
rm "$TMPFILE"   # temporäre Datei entfernen
