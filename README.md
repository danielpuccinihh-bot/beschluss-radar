# Beschluss-Radar Eimsbüttel (Prototyp)

Verfolgt, was aus Beschlüssen und Anträgen der Volt-Fraktion in der Bezirksversammlung Eimsbüttel geworden ist: Beschluss, Rückmeldung der Verwaltung, Vergleichsfälle und Entwurf für den nächsten Schritt.

- `index.html`: die fertige Seite, einfach im Browser öffnen. Momentaufnahme vom 22. Dezember 2026.
- `lade.ps1`: lädt Metadaten und Volltexte in den Ordner `daten/` (nicht im Repository).

## Daten laden

```powershell
.\lade.ps1 -Index
.\lade.ps1 -Nummern 22-2514,22-2658
```

Der erste Befehl holt die Liste aller Drucksachen aus dem Transparenzportal Hamburg, der zweite einzelne Volltexte vom Sitzungsdienst. Dessen Server braucht rund 15 Sekunden pro Seite.

## Offene Punkte

- **robots.txt:** Der Sitzungsdienst schließt automatische Abrufe derzeit aus. Das muss vor einem Dauerbetrieb geklärt sein.
- **Auswertung:** Die Einschätzungen und Entwürfe hat eine KI einmalig erstellt. Sie stehen fest in `index.html` und müssen vor jeder Verwendung geprüft werden.
- **Lücken:** Mündliche Berichte, Anlagen und noch nicht veröffentlichte Protokolle sind nicht erfasst.

## Quelle

Freie und Hansestadt Hamburg, Bezirksversammlungen Eimsbüttel und Altona, [Datenlizenz Deutschland – Namensnennung 2.0](https://www.govdata.de/dl-de/by-2-0). Texte gekürzt und zusammengefasst.

## Seite

https://danielpuccinihh-bot.github.io/beschluss-radar/ (inoffizieller Prototyp)
