=== Fotospur ===
Requires at least: 6.5
Requires PHP: 7.4
Stable tag: 1.1.2
License: MIT

Block „Fotospur“: Fotos einer Tour an der Stelle der Tourspur-Strecke, an der sie aufgenommen wurden.

== Installation ==

1. In WordPress unter „Plugins > Installieren > Plugin hochladen“ die Datei tourspur-fotospur.zip auswählen und installieren.
2. Das Plugin „Fotospur“ aktivieren.
3. Für die Tourspur-App: unter „Benutzer > Profil“ ein Anwendungspasswort anlegen und es zusammen mit Website-Adresse und Benutzername in Tourspur unter „Einstellungen > WordPress“ eintragen.
   Die Website muss über https erreichbar sein.

Hinweis für Nutzer der ersten Version (rollermomente-fotospur): erst dieses Plugin aktivieren, dann das alte deaktivieren und löschen. Bestehende Beiträge funktionieren weiter.

== Benutzung ==

1. In einem Beitrag den Block „Fotospur“ einfügen.
2. „GPX-Datei auswählen“: die aus Tourspur exportierte GPX-Datei hochladen oder auswählen.
3. „Fotos auswählen“: die Fotos der Tour hochladen oder auswählen.

Der Block liest Aufnahmezeit und Ort aus den Fotos und setzt sie an die passende Stelle der Strecke.
Fotos ohne diese Angaben werden in der gewählten Reihenfolge verteilt; ein Hinweis darauf ist nur für angemeldete Redakteure sichtbar.
Mehrere Fotos von derselben Stelle teilen sich einen Punkt. Beim Abspielen werden sie nacheinander gezeigt, mit den Pfeilen im Foto lässt sich von Hand blättern.
Die Strecke wird ohne Kartendienst gezeichnet, es werden keine Daten an Dritte übertragen.

== Änderungen ==

= 1.1.2 =
* Sicherheit: Der Streckenname wird im Block nur noch als Text angezeigt (kein HTML).
* Sicherheit: GPX-Uploads werden geprüft. Dateien mit eingebettetem HTML, Skript oder DTD werden abgelehnt.

= 1.1.1 =
* Mehrere Fotos von derselben Stelle teilen sich einen Punkt auf der Karte (z. B. „3–5“). Beim Abspielen werden sie nacheinander gezeigt, von Hand lässt sich mit ‹ › blättern.

= 1.1.0 =
* Block heißt jetzt „tourspur/fotospur“. Der frühere Name „rollermomente/fotospur“ wird für bestehende Beiträge weiter unterstützt.

== Schrift ==

Enthält IBM Plex Mono (c) IBM Corp., lizenziert unter der SIL Open Font License 1.1 (https://openfontlicense.org).
