#!/bin/bash

# Prüfe Eingabedatei (Existenz und Lesbarkeit)
if [[ ! -f "$1" ]] || [[ ! -r "$1" ]]; then
    echo "Eingabedatei kann nicht gelesen werden."
    exit 1
fi

INPUTFILE="$1"                 # Pfad zur (komprimierten) Eingabedatei (.gz erwartet)
SCRIPTDIR=$(dirname "$0")       # Verzeichnis dieses Skripts Ausgabe wird hier erzeugt

# Kopfzeile (Header) extrahieren und Zeilenenden entfernen
zcat "$INPUTFILE" | head -1 | tr -d '\r' > "$SCRIPTDIR/studierende.csv"

# Die restlichen Zeilen sortieren zuerst Nachname (Spalte 2), dann Vorname (Spalte 1)
# Optionen: -t";" (Semikolon als Trenner), -k2,2 (Primärschlüssel Spalte2), -k1,1 (Sekundärschlüssel Spalte1)
zcat "$INPUTFILE" | tail -n +2 | sort -t";" -k2,2 -k1,1 >> "$SCRIPTDIR/studierende.csv"