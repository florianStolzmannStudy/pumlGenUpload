# PlantUML Confluence Sync

Automatisiertes Tool zum Generieren von PNG-Diagrammen und Synchronisieren mit Confluence-Seiten.

## 1. Voraussetzungen
* **Java** (aus dem System installiert)
* **PlantUML JAR** (v1.2026.1) im Hauptverzeichnis:  
  [Download JAR](https://repo1.maven.org/maven2/net/sourceforge/plantuml/plantuml/1.2026.1/plantuml-1.2026.1.jar)

## 2. Namenskonvention
Dateien im Ordner `diagramme/` müssen folgendem Muster entsprechen:  
`ConfluenceSeitenName__Dateiname.puml` 
* Beispiel: `KonzeptseiteTAAWebservice__Sequenzdiagramm.puml`

## 3. Verwendung
1. Starten

```bash 
 ./start_generate.sh
```

2. **Passwort** des TU bei Aufforderung eingeben (wird nicht angezeigt).

## 4. Features
* **Cleanup:** Bilder werden nach dem Upload aus `tempFiles/` gelöscht.
* **Versioning:** Confluence erstellt automatisch neue Versionen bestehender Anhänge.
* **Sicherheit:** Passwortabfrage erfolgt interaktiv; Fenster bleibt zur Kontrolle am Ende offen.