# Inhaltsfilter-Explorer für den Flint 4

**v0.2.4** · Experimentell · [English](../README.md)

0.2.4 verlinkt alle App-Namen im Live-Protokoll mit einer Google-Suche. Für eine unveränderte Installation von 0.2.3 oder die bekannte erste 0.2.4 im lokalen Projektordner ausführen.

```sh
sh flint4.sh update-check 192.168.8.1 &&
sh flint4.sh update 192.168.8.1
```

Danach das Admin Panel mit **⌘⇧R** ohne Cache neu laden. Das Update von 0.2.3 auf 0.2.4 wurde vom Maintainer auf einem Flint 4 erfolgreich durchgeführt. Auch die korrigierten Google-Suchen ausschließlich nach dem App-Namen wurden vom Maintainer auf dem Flint 4 erfolgreich geprüft. Die folgenden Hardware-Ergebnisse und Bilder beziehen sich auf 0.2.3.

Wir haben das Update von RC3 auf v0.2.3 auf einem Flint 4 (GL-BE14000) mit **Firmware 4.11.0 Beta 7** und Revision `r32295+935-c25265953b` getestet. Gerätefilter, Suche, Pause, Fortsetzen und der automatische Sprachwechsel zwischen Deutsch und Englisch funktionierten. Die vorübergehend gesperrte Testadresse `192.0.2.123` erschien im Live-Protokoll. Nach dem Hinzufügen und Entfernen der Regel lief die Erfassung jeweils wieder an.

Die Bilder zeigen die Offline-Demo von v0.2.3 mit erfundenen Geräten. Neuinstallation und Rückkehr zur vorherigen Version müssen noch separat auf Hardware getestet werden.

## Update von RC3 auf 0.2.3

Ersetze `ROUTER` durch die Adresse deines Routers. Mit `sh flint4.sh final-check ROUTER` wird die vorhandene Installation geprüft. Bei Erfolg aktualisiert `sh flint4.sh final-update ROUTER` die Oberfläche, die RPC-Version und den Wiederanlauf-Fix gemeinsam. Der Dienst und seine Einstellungen bleiben erhalten. Anschließend das Admin Panel ohne Cache neu laden. Die Sicherung kann mit `sh flint4.sh final-revert ROUTER` wiederhergestellt werden. Danach für weitere Änderungen das passende RC3-Paket verwenden.

## Ohne Router ausprobieren

Entpacke das gesamte ZIP und öffne [demo/index.html](../demo/index.html) lokal im Browser. Wähle **Inhaltsfilter-Explorer öffnen → Live-Protokoll → Laptop → Mehrdeutig**. Die Demo arbeitet mit erfundenen Daten. Bei deutscher Browsersprache erscheinen deutsche Texte, sonst englische.

## Was wird angezeigt?

Die ersten drei Reiter zeigen Zuordnungen aus den Filterregeln, Apps und die aktuelle IP-Sperrliste. Das Live-Protokoll gruppiert IPv4-Pakete nach Quelle, Ziel und Regel. Die Paketanzahl sagt nichts über die Anzahl besuchter Webseiten aus. DNS-Hinweise gelten für das ganze Netz. Eine IP kann zu mehreren Domains gehören.

In v0.2.4 öffnet ein Klick auf einen App-Namen im Live-Protokoll eine Google-Suche nach dem App-Namen in einem neuen Tab. Das funktioniert auch für später hinzukommende Apps und für die App-Namen unter **Mehrdeutig**. Gehören mehrere Apps zu einer Domain, erhält jede einen eigenen Link. Ein Klick auf die Regel **Netify** sucht nach „Netify“. Erst der Klick öffnet Google. Gerätenamen, IP-Adressen und Domainhinweise werden nicht an die Suche angehängt. Der Browser sendet keinen Referrer. Ohne App-Hinweis gibt es keinen App-Link.

Die Erfassung bleibt nach einer Neuinstallation aus. Nach dem Start liegt der Verlauf im RAM. Die Auswahl von 5, 15, 30 oder 60 Minuten gilt für alle Admin-Sitzungen. Pause hält die Anzeige an. Die Erfassung läuft weiter. CSV-Dateien können Gerätenamen und Netzwerkdaten enthalten.

## Upgrade und Rückkehr zur vorherigen Version

Sichere die Routerkonfiguration separat und halte einen zweiten Zugang bereit. Schließe das Admin Panel. Für unveränderte Installationen von v0.2.2 oder v0.2.3-rc.2 starte im entpackten Ordner von v0.2.3 und ersetze die Beispieladresse.

```sh
ROUTER=192.0.2.1
sh flint4.sh upgrade-check "$ROUTER"
```

Die Vorprüfung verändert die laufende Installation nicht. Bei v0.2.2 muss die ursprüngliche Startseite unter `/root/flint4-fce-0.1.0/original` vorhanden sein. Bei Abweichungen abbrechen.

1. Erst nach bestandener Prüfung mit `sh flint4.sh upgrade "$ROUTER"` aktualisieren. Den ausgegebenen Sicherungspfad unter `/root/fce-upgrade.XXXXXX` aufbewahren.
2. Mit `sh flint4.sh status "$ROUTER"` prüfen. Admin Panel ohne Cache neu laden und Version, Live-Protokoll und Zeitraum kontrollieren.
3. Bei Bedarf mit `sh flint4.sh rollback "$ROUTER"` aus demselben v0.2.3-Ordner zurückwechseln. Den Zustand mit den Werkzeugen der alten Version prüfen. Während einer Migration ist `remove` gesperrt.

RC2 behält den laufenden Dienst. Bei v0.2.2 übernimmt v0.2.3 den Dienststatus, den Autostart und die aktive Verlaufsdauer. Die bisherigen Dateien bleiben für die Rückkehr erhalten. Die Paketzähler können zurückgesetzt werden. Der RAM-Verlauf gehört nicht zur Sicherung. Alte Laufzeitdaten können bis zum Neustart im RAM bleiben.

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

| Domains | Apps |
| --- | --- |
| ![Domainregeln](de/01-Domains.png) | ![Apps](de/02-Apps.png) |

![Live-Protokoll](de/03-Live.png)
![Mehrere mögliche Domains für eine IP](de/04-Shared-IP.png)
