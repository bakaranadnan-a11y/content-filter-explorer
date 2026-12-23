# Content Filter Explorer v0.2.4 · Experimentell

Ein Klick auf **Netify** im Live-Protokoll öffnet eine Erklärung und Details zum ausgewählten Treffer. Das Fenster folgt der Sprache des Admin Panels und zeigt Quelle, Ziel, Paketanzahl und den ungefähren Zeitpunkt.

Die Erklärung beschreibt die Verbindungsmarkierung `netify-block` und die Grenzen der Zuordnung zu Apps und Domains. Sie erklärt auch, warum Pakete in beide Richtungen erscheinen können. Ein Netify-Treffer allein belegt keine schädliche Webseite.

Eine unveränderte Installation von 0.2.3 lässt sich aus dem Projektordner mit `sh flint4.sh update-check ROUTER` und `sh flint4.sh update ROUTER` aktualisieren. Der Updater prüft die installierten Dateien, erstellt eine geprüfte Sicherung und stellt bei einem Fehler während des Austauschs die bisherigen Dateien wieder her. Danach das Admin Panel ohne Cache neu laden.

Die bisherigen Dienst- und RPC-Pfade mit `fce023` bleiben aus Kompatibilitätsgründen bestehen. Oberfläche und Snapshot-RPC melden 0.2.4.

Das Update von 0.2.3 auf 0.2.4 wurde vom Maintainer auf einem Flint 4 erfolgreich durchgeführt. Die neue Erklärung muss noch gesondert auf dem Gerät geprüft werden. Die Offline-Tests prüfen beide Sprachen, Vorprüfung, Integrität, erneute Installation und die Wiederherstellung nach einem simulierten Schreibfehler. Der lokale Browserstart war in der Entwicklungsumgebung blockiert. Siehe [Installationsanleitung](INSTALL.md) und [Änderungen](../CHANGELOG.md). Die Bilder im Repository zeigen noch die Demo von 0.2.3.
