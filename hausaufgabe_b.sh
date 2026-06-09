#!/bin/bash

# Eingabedatei prüfen
if [[ ! -f "$1" ]] || [[ ! -r "$1" ]]; then
    echo "Eingabedatei kann nicht gelesen werden."
    exit 1
fi

INPUTFILE="$1"
SCRIPTDIR=$(dirname "$0")

# Kopfzeile aus der Originaldatei extrahieren
zcat "$INPUTFILE" | head -1 | tr -d '\r' > "$SCRIPTDIR/studierende.csv"

# Restliche Zeilen nach Nachname (Spalte 2), dann Vorname (Spalte 1) sortieren
# -t; = Semikolon als Trennzeichen, -k2,2 = nach Spalte 2, -k1,1 = dann Spalte 1
zcat "$INPUTFILE" | tail -n +2 | sort -t";" -k2,2 -k1,1 >> "$SCRIPTDIR/studierende.csv"