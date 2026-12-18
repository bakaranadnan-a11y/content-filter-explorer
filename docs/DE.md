# Inhaltsfilter-Explorer für den Flint 4

**v0.2.3-rc.2** ist ein experimenteller Kandidat für die erste eigenständige Installation. Die Bildschirmfotos zeigen v0.2.2 im praktischen Einsatz. Der neue Installer wurde bisher in einer Simulation geprüft. Ein Test auf echter Hardware steht aus.

**Wenn bei dir schon FCE läuft, behalte diese Version.** Dieser Kandidat bietet keinen Upgrade-Pfad. Er erwartet die unveränderte Startseite und die passenden Originaldateien der Firmware 4.11.0 Beta 7 auf dem GL-BE14000 mit Revision `r32295+935-c25265953b`.

## Ohne Router ausprobieren

Entpacke das gesamte ZIP und öffne [demo/index.html](../demo/index.html) lokal im Browser. Wähle **Inhaltsfilter-Explorer öffnen → Live-Protokoll → Laptop → Mehrdeutig**. Die Demo arbeitet mit erfundenen Daten. Bei deutscher Browsersprache erscheinen deutsche Texte, sonst englische.

## Was wird angezeigt?

Die ersten drei Reiter zeigen Zuordnungen aus den Filterregeln, Apps und die aktuelle IP-Sperrliste. Das Live-Protokoll gruppiert IPv4-Pakete nach Quelle, Ziel und Regel. Die Paketanzahl sagt nichts über die Anzahl besuchter Webseiten aus. DNS-Hinweise gelten für das ganze Netz. Eine IP kann zu mehreren Domains gehören.

Die Erfassung bleibt nach der Installation aus. Nach dem Start liegt der Verlauf im RAM. Die Auswahl von 5, 15, 30 oder 60 Minuten gilt für alle Admin-Sitzungen. Pause hält die Anzeige an. Die Erfassung läuft weiter. CSV-Dateien können Gerätenamen und Netzwerkdaten enthalten.

## Test auf einem separaten Gerät

Lies vorher die [Installationsanleitung](INSTALL.md). Sichere die Konfiguration und eigene Dateien separat. Halte einen zweiten Zugang bereit. Die Skripte benötigen SSH als root. Die Beispieladresse ist durch die eigene Routeradresse zu ersetzen. Im entpackten Hauptordner starten.

```sh
ROUTER=192.0.2.1
sh flint4.sh check "$ROUTER"
```

Nur bei erfolgreicher Prüfung auf einem geeigneten Testgerät fortfahren. Bei Abweichungen abbrechen und die Ursache prüfen. Die Prüfsummen und Modellprüfungen müssen erhalten bleiben.

| Befehl | Wirkung |
| --- | --- |
| `sh flint4.sh install "$ROUTER"` | Startseite sichern, Oberfläche und Dienst installieren. Danach Admin Panel neu laden. |
| `sh flint4.sh start "$ROUTER"` | Erfassung starten und zwei Beobachtungsregeln einfügen. |
| `sh flint4.sh status "$ROUTER"` | Dienst, Autostart und Regeln prüfen. |
| `sh flint4.sh perf "$ROUTER"` | Auslastung fünf Sekunden lang messen. |
| `sh flint4.sh enable "$ROUTER"` | Autostart nach erfolgreichem Start aktivieren. |
| `sh flint4.sh disable "$ROUTER"` | Nur den Autostart deaktivieren. |
| `sh flint4.sh stop "$ROUTER"` | Erfassung und Autostart beenden, Laufzeitdaten und erkannte Messregeln entfernen. |
| `sh flint4.sh remove "$ROUTER"` | FCE entfernen und geprüfte Startseite wiederherstellen. |

Vor einem Firmwarewechsel mit dem passenden Paket entfernen. Die separate Sicherung in `/root/fce-023.*/` bleibt erhalten. Bei einem Abbruch den Zustand per SSH prüfen. Keine alte Startseite in eine andere Firmware kopieren.

[Zur Projektseite](../README.md) · [Daten und Grenzen](DATA.md)

## Sprache und Bildschirmfotos

Im Kopf des Explorers kannst du zwischen **Automatisch**, **Deutsch** und **English** wechseln. Der Browser merkt sich die Auswahl, sofern lokaler Speicher verfügbar ist. Beim Wechsel öffnet sich derselbe Reiter mit zurückgesetzten Filtern. Die Erfassung und die Verlaufsdauer auf dem Router bleiben unverändert.

Diese vier maskierten Aufnahmen stammen aus dem praktischen Einsatz von v0.2.2.

![Schaltfläche im Admin Panel](screenshots/01-Content-Filter.png)
![Live-Protokoll](screenshots/02-Live-Monitor.png)
![Gemeinsame Zieladresse](screenshots/03-Shared-IP.png)
![Mögliche Domains](screenshots/04-Possible-Domains.png)
