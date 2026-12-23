# Content Filter Explorer v0.2.4 · Experimentell

Ein Klick auf einen App-Namen im Live-Protokoll öffnet eine Google-Suche nach dem App-Namen in einem neuen Tab. Diese Links gibt es auch für Apps unter **Mehrdeutig**. Bei mehreren Apps pro Domain erhält jede einen eigenen Link. Neue App-Namen benötigen keine Beschreibungsliste. Die Regel Netify verlinkt eine Suche nach „Netify“.

Die Suche startet erst beim Klick. Die Suchanfrage enthält keine Gerätenamen, IP-Adressen oder DNS-Namen. Die Links unterdrücken den Referrer. Ohne App-Hinweis wird kein App-Link angezeigt.

Eine unveränderte Installation von 0.2.3 oder die bekannte erste 0.2.4 lässt sich aus dem Projektordner mit `sh flint4.sh update-check ROUTER` und `sh flint4.sh update ROUTER` aktualisieren. Der Updater prüft die installierten Dateien, erstellt eine geprüfte Sicherung und stellt bei einem Fehler während des Austauschs die bisherigen Dateien wieder her. Danach das Admin Panel ohne Cache neu laden.

Die bisherigen Dienst- und RPC-Pfade mit `fce023` bleiben aus Kompatibilitätsgründen bestehen. Oberfläche und Snapshot-RPC melden 0.2.4.

Das Update von 0.2.3 auf 0.2.4 wurde vom Maintainer auf einem Flint 4 erfolgreich durchgeführt. Auch die korrigierten Google-Suchen ausschließlich nach dem App-Namen wurden vom Maintainer auf dem Flint 4 erfolgreich geprüft. Die Offline-Tests prüfen beide Sprachen, Vorprüfung, Integrität, erneute Installation und die Wiederherstellung nach einem simulierten Schreibfehler. Der automatisierte Browserstart war in der Entwicklungsumgebung blockiert. Eine manuelle Prüfung der deutschen Offline-Demo in Chrome bestätigte die App-Links, die Google-Suche in einem neuen Tab und die Links unter Mehrdeutig. Siehe [Installationsanleitung](INSTALL.md) und [Änderungen](../CHANGELOG.md). Die Bilder im Repository zeigen noch die Demo von 0.2.3.
