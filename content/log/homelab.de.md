+++
title = "homelab: der ganze Server als Textdateien"
date = 2026-11-23T19:00:00Z
summary = "Wie ein einziges Skript aus einem Raspberry Pi meine eigene private Cloud mit etwa 30 Apps macht, erreichbar von meinen Geräten und von niemandem sonst."
tags = ["Mission", "Linux", "Docker", "IaC"]
+++

Wenn du [Hello World]({{< relref "/log/hello-world" >}}) gelesen hast, weißt du, wie das hier anfängt. Kurz vor der Uni habe ich mir den Raspberry Pi gekauft, von dem ich im Internet so viel gehört hatte, um die Abstraktionsbarriere zu durchbrechen und endlich mal Hardware anzufassen. Passiert ist dann, dass ich tagtäglich mit Linux und SSH zu tun hatte und am Ende bei DevOps- und Sysadmin-Fähigkeiten gelandet bin statt bei Embedded. In diesem Beitrag geht es darum, was aus diesen Fähigkeiten geworden ist.

Der Pi kam im September 2025, im Oktober habe ich Debian, Docker Compose und Tailscale draufgepackt und mit dem Self-Hosting angefangen, und inzwischen laufen darauf ein paar Dutzend Apps. Bei so vielen ist die einzige echte Dokumentation eines von Hand eingerichteten Servers das eigene Gedächtnis, und das ist ein schlechter Ort für einen Server: Wenn die Platte stirbt, ist alles weg, mitsamt jedem Passwort, das du dafür erzeugt hast.

Deshalb schreibt das [homelab-Repo](https://github.com/spaceadler/homelab) den ganzen Server als Infrastructure as Code auf: ein Ordner voller Textdateien und ein einziges Skript, `install.sh`, das einen frischen 64-Bit-Rechner mit Debian oder Ubuntu (der Referenzaufbau ist ein Pi 4) in eine private Cloud mit etwa 30 Apps verwandelt. Der Test, den ich dabei im Kopf habe, ist ein Brand. Wenn der Pi abfackelt, kaufe ich einen neuen, klone das Repo, spiele das Backup zurück, starte das Skript, und alles ist wieder so wie vorher. Mein eigenes `~/homelab` hat dieselbe Struktur wie das Repo: `containers/` mit einem Ordner pro App, `storage/` mit meinen Dateien als ganz normale Ordner, `backup/`, `dev/` für meine Repos und `mailbox/` als Eingang für unsortierte Dateien.

## Wozu das Ganze

Für mich läuft es darauf hinaus, dass ich meine Dateien lieber besitze als miete. Fotos, Musik, Notizen, Dokumente, Kalender und Passwörter liegen auf einer Platte bei mir zu Hause, in ganz normalen Ordnern, und reinkommen kann man nur über meine eigenen Geräte. Die lange Version dieses Arguments steht im [TL;DR](https://github.com/spaceadler/homelab/blob/main/abstract.md) des Repos (auf Englisch); hier geht es darum, wie es funktioniert.

## Was das Skript macht

`install.sh` geht jedes Mal dieselben Schritte durch. Zuerst der Host: Docker, Tailscale und die Firewall (dazu gleich mehr). Dann die Apps, die du aus `containers/catalog.tsv` auswählst, einer tabulatorgetrennten Datei mit einer Zeile pro App (Ordner, Subdomain, Port, Icon, Name und eine Kurzbeschreibung); die Kern-Apps werden immer installiert, und das sind nginx, Pi-hole, Vaultwarden und der Startbildschirm. Dann die Secrets, bei denen jedes Passwort und jeder Schlüssel direkt auf dem Rechner mit `openssl` erzeugt wird. Dann die Konfiguration, also bekommt jede App ihre `.env` und ihre nginx-Route, und Pi-hole bekommt einen einzigen Wildcard-DNS-Eintrag, der alle abdeckt. Und zum Schluss fahren die Apps hoch, nginx lädt neu, und der Startbildschirm verbindet sich.

Das Beste daran ist, dass du es jederzeit nochmal laufen lassen kannst. So fügst du eine App hinzu, änderst eine Einstellung oder machst ein Update, und es stoppt oder löscht dabei nie etwas.

Die Secrets waren der fummelige Teil. Jeder App-Ordner hat eine `.env.example` mit Platzhaltern wie `__PASS__` (32 Buchstaben und Ziffern) oder `__HEX64__`, und das Skript füllt jeden davon genau einmal aus. Danach bleibt der App-Teil ihrer `.env` unangetastet, denn das Datenbankpasswort einer App neu zu erzeugen, die schon eine Datenbank hat, ist eine super Methode, sich selbst auszusperren. Bekommt eine App später eine neue Einstellung, wird nur dieser neue Schlüssel angehängt. Die `.env`-Dateien sind `chmod 600` und landen nie in einem Commit, und wo eine Upstream-Compose-Datei einen öffentlichen Standardwert mitbringt (zum Beispiel Dawarichs `SECRET_KEY_BASE=CHANGE_ME`), macht das Repo den Wert zur Pflicht und erzeugt ihn.

Jeder App-Ordner folgt demselben Vertrag: `docker-compose.yml` (das Rezept), `.env.example` (die Einstellungen) und `nginx.conf.template` (die Route, zum Beispiel `gallery.*` zum Port von Immich). Alles, was Pflicht ist, steht als `${VAR:?run ./install.sh}` da, sodass ein fehlender Wert laut scheitert, statt still zu einem leeren String zu werden. Apps, die mehr brauchen, bekommen Hooks: `configure.sh` läuft bei jeder Installation, `post-start.sh` läuft, sobald die App oben ist (Vaultwarden richtet damit `tailscale serve` ein), und `pre-start.sh` kann eine App zurückhalten. Mein Liebling ist Kiwix: Sein `pre-start.sh` endet mit 10, was "starte mich noch nicht" heißt, bis du ihm tatsächlich eine `.zim`-Datei gegeben hast.

Für den Speicher gibt es eine Regel, und die hält die Backups vernünftig. Alles, was du verlieren würdest, kommt in einen normalen `./ordner`, den die Backups kopieren und den du auf einen neuen Rechner mitnehmen kannst. Alles, was die App selbst wieder aufbauen kann (Caches, Job-Queues, Suchindizes, heruntergeladene Modelle), kommt in ein Docker-Volume, damit es die Backups nicht aufbläht. Deine Fotos sind also einfach Fotos in einem Ordner, und wenn alles kaputtgeht, steckst du die Platte an irgendeinen Computer und ziehst sie raus.

## Wie alles verbunden ist

Das Ziel ist schnell gesagt: Nichts im Homelab antwortet dem Internet oder meinem WLAN zu Hause, nur Geräten in meinem Tailnet. Der Router leitet überhaupt keine Ports weiter, weil Tailscale nur ausgehende Verbindungen aufbaut und sich selbst durch das NAT schlägt.

{{< diagram viewbox="0 0 760 300" caption="Von einem Gerät im Tailnet bis zu einer App. Das Heimnetz bekommt nichts." alt="Geräte im Tailnet erreichen den Homelab-Host über Tailscale. Pi-hole löst jeden Namen unter homelab.local auf die Tailscale-IP des Hosts auf, nginx auf Port 80 leitet jeden Namen an seine App weiter, und Vaultwarden ist nur über HTTPS mit tailscale serve erreichbar. Verbindungen aus dem Heimnetz verwirft die Firewall." >}}
<defs><marker id="hl-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path class="arrow" d="M0,0 L10,5 L0,10 z"/></marker></defs>
<rect class="dashed" x="350" y="20" width="390" height="265"/>
<text class="label" x="545" y="40">Homelab-Host, nur Tailscale-IP</text>
<line x1="150" y1="130" x2="188" y2="130" marker-end="url(#hl-arrow)"/>
<path d="M320,130 L345,130"/>
<path d="M345,75 L345,215"/>
<line x1="345" y1="75" x2="368" y2="75" marker-end="url(#hl-arrow)"/>
<line x1="345" y1="145" x2="368" y2="145" marker-end="url(#hl-arrow)"/>
<line x1="345" y1="215" x2="368" y2="215" marker-end="url(#hl-arrow)"/>
<line x1="530" y1="145" x2="578" y2="145" marker-end="url(#hl-arrow)"/>
<line x1="530" y1="215" x2="578" y2="215" marker-end="url(#hl-arrow)"/>
<line class="dashed" x1="150" y1="250" x2="348" y2="250" marker-end="url(#hl-arrow)"/>
<rect class="fill" x="20" y="110" width="130" height="40"/><text x="85" y="135">Geräte</text>
<rect class="fill" x="190" y="110" width="130" height="40"/><text x="255" y="135">Tailscale</text>
<rect class="fill" x="370" y="55" width="160" height="40"/><text x="450" y="80">Pi-hole :53</text>
<rect class="fill" x="370" y="125" width="160" height="40"/><text x="450" y="150">nginx :80</text>
<rect class="fill" x="370" y="195" width="160" height="40"/><text x="450" y="220">tailscale serve</text>
<rect class="fill" x="580" y="125" width="140" height="40"/><text x="650" y="150">Apps</text>
<rect class="fill" x="580" y="195" width="140" height="40"/><text x="650" y="220">Vaultwarden</text>
<rect class="fill" x="20" y="230" width="130" height="40"/><text x="85" y="255">Heimnetz</text>
<text class="label" x="450" y="113">*.homelab.local</text>
<text class="label" x="450" y="183">nach Name, zum App-Port</text>
<text class="label" x="450" y="253">HTTPS</text>
<text class="label" x="250" y="242">von der Firewall verworfen</text>
{{< /diagram >}}

Vom Handy bis zu einer App sind es drei Schritte. Pi-hole hat einen Wildcard-Eintrag, der jeden Namen unter `*.homelab.local` auf die Tailscale-IP des Rechners schickt. nginx auf Port 80 sucht die App anhand des Namens aus (das ist zwar einfaches HTTP, aber es läuft nur innerhalb des WireGuard-Tunnels) und leitet an den Port der App weiter. Vaultwarden ist die Ausnahme: Es hängt an 127.0.0.1 und ist nur über echtes HTTPS mit `tailscale serve` erreichbar, denn ein Passwortmanager hat auf einfachem HTTP nichts verloren.

Die Firewall hat den Haken, vor dem ich jeden warnen würde. ufw blockt alles, was über die physischen Netzwerkkarten reinkommt, und das deckt alles ab, was direkt auf dem Host läuft. Ports, die Docker veröffentlicht, laufen aber gar nicht erst durch die Regeln von ufw: Docker leitet sie per DNAT um und schickt sie durch seine eigene FORWARD-Chain. Deshalb schreibt `install.sh` zusätzlich eine Regel in `DOCKER-USER`, die eine Chain, die Docker dir überlässt, und die verwirft neue Verbindungen von genau diesen Karten. Antworten auf Verbindungen, die die Container selbst aufgemacht haben, kommen weiter durch, und `tailscale0` bleibt unberührt. Aus dem Heimnetz antwortet nichts, über Tailscale alles. (Pi-hole musste auch noch einen kleinen Kampf gewinnen: Auf Systemen mit systemd-resolved, etwa Ubuntu, ist Port 53 schon belegt, also schiebt das Skript systemd-resolved vorher von dort weg.)

## Der Startbildschirm

`http://homelab.local` öffnet [adlerOS](https://github.com/spaceadler/adleros), einen Startbildschirm mit App Store im Stil von umbrelOS. Er hat in diesem Repo angefangen, ist am 2026-10-17 in ein eigenes umgezogen und hat am 2026-11-20 Version 1.0 erreicht. Spannend ist vor allem, was er nicht darf. adlerOS bekommt keinen Docker-Zugriff und kein Root. Wenn du auf "Update" oder "Backup" drückst, schreibt es eine Anfrage in eine Warteschlange, und ein kleiner Helfer (ein systemd-Dienst, der unter meinem Benutzer läuft) führt nur die Aktionen aus, die in `scripts/agent/actions.json` stehen. Das Schlimmste, was ein kompromittierter Startbildschirm also tun könnte, ist, um eine davon zu bitten: eine App stoppen oder löschen (die Daten bleiben), eine aus dem Katalog installieren oder eine Compose-Datei starten, die schon da ist. Neustart, Herunterfahren und Löschen brauchen zusätzlich den Admin-Modus, und der will mein Passwort.

## Backups

Die Backups folgen 3-2-1: drei Kopien auf zwei verschiedenen Rechnern, eine davon außer Haus, gebaut aus Syncthing und einer verschlüsselten Cloud, sodass kein Anbieter jemals eine lesbare Kopie hat. `backup.sh` stoppt jeden laufenden Stack, kopiert `containers/` (Konfigurationen, Secrets und App-Datenbanken) mit exakten Rechten in einen datierten Ordner und startet alles wieder. Das Stoppen ist genau der Punkt, denn die Dateien einer laufenden Datenbank ändern sich mitten im Kopieren und kommen kaputt an, während eine gestoppte ein konsistenter Schnappschuss ist. Deshalb wird `containers/` selbst auch nirgendwohin synchronisiert.

## Wovor ich einen Freund warnen würde

Perfekt ist es nicht, und die Doku sagt das auch. Glance, Cup und der Beszel-Agent hängen `/var/run/docker.sock` ein, um deine Container anzuzeigen, und Dockers API hat keinen Nur-Lese-Modus, also könnte jeder von ihnen Docker steuern, wenn er kompromittiert wäre. Syncthing und File Browser sehen den ganzen Homelab-Ordner, `.env`-Dateien inklusive, also würde eine Syncthing-Freigabe des Repo-Wurzelordners deine Secrets gleich mitschicken. Und `backup.sh` kopiert die Secrets auch, also hält jeder Ort, an dem die Backups landen, die Schlüssel zum ganzen Lab.

## Der eine öffentliche Teil

Genau eine Sache auf dem Pi ist aus dem Internet erreichbar, und die liest du gerade. spaceadler.com geht über einen Cloudflare Tunnel raus, der auch nur nach außen wählt, also ist immer noch kein Port weitergeleitet, und keine Adresse zeigt auf mein Zuhause. Das nginx der Seite sitzt in einem Docker-Netz, das nirgendwohin eine Route hat außer zum Tunnel.

Das Lustige daran ist, dass das derselbe Pi aus Hello World ist, der, den ich gekauft habe, um näher an die Hardware zu kommen. Das hat er nie wirklich geschafft, aber er betreibt meine Fotos, meine Musik, meine Passwörter und diese Website, und jedes Stück davon ist aufgeschrieben.
