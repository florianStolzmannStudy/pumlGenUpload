#!/bin/bash

# --- Konfiguration ---
JAR_FILE="plantuml-1.2026.1.jar"
SOURCE_DIR="diagramme"
OUTPUT_DIR="tempFiles"

# --- Confluence Konfiguration ---
CONFLUENCE_URL="https://deine-domain.atlassian.net/wiki"
USER="dein_benutzername"
SPACE_KEY="PROJ"

# 1. Passwort-Abfrage (Eingabe bleibt unsichtbar)
echo "Anmeldung fuer Confluence-Benutzer: $USER"
read -s -p "Passwort/API-Token eingeben: " PASS
echo ""

# Erzeugung des Tokens für Basic Auth (Wichtig: Basic statt Bearer)
AUTH_TOKEN=$(echo -n "$USER:$PASS" | base64)

echo "INFO: Starte Prozess..."

# 2. JAR-Pruefung
if [ ! -f "$JAR_FILE" ]; then
    echo "ERROR: $JAR_FILE nicht gefunden."
    echo ""
    read -p "Druecke Enter zum Beenden..."
    exit 1
fi

# 3. Diagramme generieren
rm -rf "$OUTPUT_DIR"
mkdir -p "$OUTPUT_DIR"

if [ -d "$SOURCE_DIR" ]; then
    echo "INFO: Erzeuge Bilder mit PlantUML..."
    # -S Parameter injizieren Design-Vorgaben direkt (keine Config-Datei nötig)
    java -jar "$JAR_FILE" \
         -S"skinparam classAttributeIconSize 0" \
         -S"hide circles" \
         -tpng -o "$(pwd)/$OUTPUT_DIR" "$SOURCE_DIR/*.puml"
else
    echo "ERROR: Quellordner $SOURCE_DIR nicht gefunden."
    read -p "Druecke Enter zum Beenden..."
    exit 1
fi

# 4. Upload nach Confluence
echo "INFO: Starte Upload..."
for FILEPATH in "$OUTPUT_DIR"/*.png; do
    [ -e "$FILEPATH" ] || continue

    FILENAME=$(basename "$FILEPATH")
    # Extrahiert den Teil vor "__" als Zielseite
    PAGE_NAME="${FILENAME%%__*}"

    if [ "$PAGE_NAME" == "$FILENAME" ]; then
        echo "WARN: Formatfehler bei $FILENAME. Erwartet: Seite__Name.png. Ueberspringe..."
        continue
    fi

    # Page ID ermitteln
    SEARCH_URL="$CONFLUENCE_URL/rest/api/content?title=${PAGE_NAME}&spaceKey=${SPACE_KEY}"
    PAGE_ID=$(curl -s -H "Authorization: Basic $AUTH_TOKEN" "$SEARCH_URL" | grep -oP '"id":"\K[^"]+')

    if [ -n "$PAGE_ID" ]; then
        echo "INFO: Upload $FILENAME -> Seite: $PAGE_NAME"

        curl -s -X POST \
             -H "Authorization: Basic $AUTH_TOKEN" \
             -H "X-Atlassian-Token: nocheck" \
             -F "file=@$FILEPATH" \
             -F "comment=Automatisches Update via Script" \
             "$CONFLUENCE_URL/rest/api/content/$PAGE_ID/child/attachment" > /dev/null

        echo "SUCCESS: $FILENAME aktualisiert."
    else
        echo "ERROR: Seite '$PAGE_NAME' wurde nicht gefunden."
    fi
done

# 5. Bereinigung (Löscht den tempFiles Ordner)
echo "INFO: Loesche temporaere Bilder..."
rm -rf "$OUTPUT_DIR"

echo "INFO: Prozess abgeschlossen."
echo ""

# Fenster offen halten (damit man die Log-Ausgaben lesen kann)
read -p "Druecke die Eingabetaste zum Beenden..."