# Inhaltsfilter-Explorer für den Flint 4

**v0.2.3** ist ein experimenteller Kandidat für Neuinstallationen und Upgrades. Die Bildschirmfotos zeigen v0.2.2 im praktischen Einsatz. Der neue Installer wurde bisher in einer Simulation geprüft. Ein Test auf echter Hardware steht aus.

**Teste zuerst auf einem separaten Gerät.** RC3 unterstützt unveränderte Installationen von v0.2.2 und v0.2.3-rc.2. Voraussetzung ist die Firmware 4.11.0 Beta 7 auf dem GL-BE14000 mit Revision `r32295+935-c25265953b`.

## Update von RC3 auf 0.2.3

Mit `sh flint4.sh final-check ROUTER` wird die vorhandene Installation geprüft. Bei Erfolg aktualisiert `sh flint4.sh final-update ROUTER` die Oberfläche, die RPC-Version und den Wiederanlauf-Fix gemeinsam. Der Dienst und seine Einstellungen bleiben erhalten. Anschließend das Admin Panel ohne Cache neu laden. Die Sicherung kann mit `sh flint4.sh final-revert ROUTER` wiederhergestellt werden. Danach für weitere Änderungen das passende RC3-Paket verwenden.

## Ohne Router ausprobieren

Entpacke das gesamte ZIP und öffne [demo/index.html](../demo/index.html) lokal im Browser. Wähle **Inhaltsfilter-Explorer öffnen → Live-Protokoll → Laptop → Mehrdeutig**. Die Demo arbeitet mit erfundenen Daten. Bei deutscher Browsersprache erscheinen deutsche Texte, sonst englische.

## Was wird angezeigt?

Die ersten drei Reiter zeigen Zuordnungen aus den Filterregeln, Apps und die aktuelle IP-Sperrliste. Das Live-Protokoll gruppiert IPv4-Pakete nach Quelle, Ziel und Regel. Die Paketanzahl sagt nichts über die Anzahl besuchter Webseiten aus. DNS-Hinweise gelten für das ganze Netz. Eine IP kann zu mehreren Domains gehören.

Die Erfassung bleibt nach einer Neuinstallation aus. Nach dem Start liegt der Verlauf im RAM. Die Auswahl von 5, 15, 30 oder 60 Minuten gilt für alle Admin-Sitzungen. Pause hält die Anzeige an. Die Erfassung läuft weiter. CSV-Dateien können Gerätenamen und Netzwerkdaten enthalten.

## Upgrade und Rückkehr zur vorherigen Version

Sichere die Routerkonfiguration separat und halte einen zweiten Zugang bereit. Schließe das Admin Panel. Ersetze die Beispieladresse im entpackten RC3-Ordner.

```sh
ROUTER=192.0.2.1
sh flint4.sh upgrade-check "$ROUTER"
```

Die Vorprüfung verändert die laufende Installation nicht. Bei v0.2.2 muss die ursprüngliche Startseite unter `/root/flint4-fce-0.1.0/original` vorhanden sein. Bei Abweichungen abbrechen.

1. Erst nach bestandener Prüfung mit `sh flint4.sh upgrade "$ROUTER"` aktualisieren. Den ausgegebenen Sicherungspfad unter `/root/fce-upgrade.XXXXXX` aufbewahren.
2. Mit `sh flint4.sh status "$ROUTER"` prüfen. Admin Panel ohne Cache neu laden und Version, Live-Protokoll und Zeitraum kontrollieren.
3. Bei Bedarf mit `sh flint4.sh rollback "$ROUTER"` aus dem RC3-Ordner zurückwechseln. Den Zustand mit den Werkzeugen der alten Version prüfen. Während einer Migration ist `remove` gesperrt.

RC2 behält den laufenden Dienst. Bei v0.2.2 übernimmt RC3 den Dienststatus, den Autostart und die aktive Verlaufsdauer. Die bisherigen Dateien bleiben für die Rückkehr erhalten. Die Paketzähler können zurückgesetzt werden. Der RAM-Verlauf gehört nicht zur Sicherung. Alte Laufzeitdaten können bis zum Neustart im RAM bleiben.

Bei Fehlern während der Umstellung versucht das Skript, den vorherigen Stand wiederherzustellen. Bei Stromausfall, fehlendem Speicher oder abgebrochener Wiederherstellung können manuelle Schritte nötig sein. Sicherung und Terminalausgabe aufbewahren.

## Neuinstallation auf einem separaten Gerät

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

Der Wiederanlauf-Fix ist in v0.2.3 enthalten. Der Watcher kann nach einem Firewall-Neuaufbau passende, unreferenzierte FCE-Sets weiterverwenden. Bei Fehlern zuerst `/tmp/fce023/action` prüfen.

Vor einem Firmwarewechsel mit dem passenden Paket entfernen. Die separate Sicherung in `/root/fce-023.*/` bleibt erhalten. Bei einem Abbruch den Zustand per SSH prüfen. Keine alte Startseite in eine andere Firmware kopieren.

[Zur Projektseite](../README.md) · [Daten und Grenzen](DATA.md)

## Sprache und Bildschirmfotos

FCE übernimmt die Sprache des Admin Panels automatisch. Deutsch und Englisch werden unterstützt; bei anderen Panel-Sprachen verwendet FCE Englisch. Die separate Sprachauswahl entfällt. Beim Sprachwechsel öffnet sich derselbe Reiter mit zurückgesetzten Filtern. Die technische RPC-Version steht im Tooltip der Versionsanzeige.

Diese vier maskierten Aufnahmen stammen aus dem praktischen Einsatz von v0.2.2.

![Schaltfläche im Admin Panel](screenshots/01-Content-Filter.png)
![Live-Protokoll](screenshots/02-Live-Monitor.png)
![Gemeinsame Zieladresse](screenshots/03-Shared-IP.png)
![Mögliche Domains](screenshots/04-Possible-Domains.png)
