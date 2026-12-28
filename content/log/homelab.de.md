+++
title = "Mein selbst gehostetes Homelab"
date = 2026-11-23T19:00:00Z
updated = 2026-12-29
summary = "Ungefähr 30 Apps auf einem Raspberry Pi 4, erreichbar nur von meinen eigenen Geräten. So ist das Ganze gewachsen, und das sind die Entscheidungen dahinter, von der Ordnerstruktur bis zu adlerOS, der Oberfläche obendrauf."
tags = ["Mission", "Linux", "Docker", "IaC"]
+++

Meine Fotos, Passwörter, Dokumente und mein Code laufen auf einem Raspberry Pi 4 mit 8 GB Arbeitsspeicher und einer SSD mit einem Terabyte. Inzwischen sind es ungefähr 30 Apps, und keine davon ist aus dem Internet erreichbar. Angefangen habe ich im September 2025, und das hier ist die technische Seite davon, in der Reihenfolge, in der alles entstanden ist, mit den Entscheidungen, die ich wieder so treffen würde, und einer Sache, die ein Jahr lang falsch war.

## Zuerst kam die Struktur

Vor der ersten App gab es eine Ordnerstruktur, und alles Weitere hängt von ihr ab. In `containers/` hat jede App ihren eigenen Ordner mit Konfiguration und Daten, und in `storage/` liegen meine Dateien als ganz normale Ordner. Was überleben muss, liegt irgendwo in `homelab/`, und für einen Umzug auf eine andere Maschine kopiert man deshalb ein einziges Verzeichnis.

Das klappt nur, wenn sich die Apps daran halten. Docker legt Daten gern in eigenen Volumes ab, irgendwo unter `/var/lib/docker`, wo man sie nicht sieht und leicht vergisst. Daraus ist bei mir eine einfache Regel geworden. Daten, die mir fehlen würden, kommen in einen Ordner neben der Konfiguration der App, und nur was sich neu erzeugen lässt, zum Beispiel Caches und Suchindizes, darf in einem Docker-Volume bleiben.

## Eine Datei pro App

Jede App ist in einer Compose-Datei beschrieben. Darin steht, was laufen soll, wo die Daten liegen und wie man die App erreicht. Das hier ist der größte Teil der Datei für Vaultwarden, meinen Passwortmanager:

```yaml {file="docker-compose.yml"}
services:
  vaultwarden:
    image: vaultwarden/server:latest
    restart: unless-stopped
    environment:
      DOMAIN: https://${VAULT_HOST}
      SIGNUPS_ALLOWED: "false"
    ports:
      - "127.0.0.1:4345:80"
    volumes:
      - ./data:/data
```

Am wichtigsten ist mir die Zeile unter `ports`. Vaultwarden hört nur auf die Maschine selbst, also kann nichts im Netzwerk direkt damit sprechen, und Tailscale setzt HTTPS davor. Weil das in einer Datei steht, kann ich es nachprüfen, ändern und in Git ablegen, und ich muss mich nicht daran erinnern, was ich vor einem Jahr angeklickt habe.

## Zugriff von unterwegs

Normalerweise öffnet man für einen Server zu Hause einen Port am Router, und das wollte ich nicht. Tailscale verbindet meine Geräte über ein verschlüsseltes Netz miteinander, und weil jede Verbindung von innen aufgebaut wird, muss der Router nichts weiterleiten. Pi-hole gibt jeder App in diesem Netz einen Namen, und nginx liest den Namen und reicht die Anfrage an die richtige App weiter.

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

An diesem Teil habe ich auch am längsten gesessen, weil Linux, SSH und Docker alle neu für mich waren. Am ersten Abend liefen nginx und ein Dashboard, und dabei habe ich es gelassen, bis ich verstanden hatte, wofür jedes Teil da ist. Die Apps kamen in den Wochen danach, und da war eine neue meistens schon Routine.

## Die Firewall, die keine war

Das ist die Sache, die falsch war. Ich hatte ufw, die übliche Firewall auf Debian und Ubuntu, so eingestellt, dass sie eingehende Verbindungen blockiert, und bin davon ausgegangen, dass damit alles abgedeckt ist. Docker ist es nicht. Wenn ein Container einen Port freigibt, leitet Docker den Verkehr über seine eigenen Regeln, und ufw bekommt ihn nie zu sehen. Jede dieser Apps hat also auch in meinem Heimnetz geantwortet. Aus dem Internet war sie nicht erreichbar, aber so hatte ich mir das trotzdem nicht vorgestellt, und aufgefallen ist es mir erst, als ich im Oktober 2026 das ganze System durchgegangen bin.

Die Lösung gehört in eine Chain namens `DOCKER-USER`, die Docker vor seinen eigenen Regeln prüft und die man selbst füllen darf. Meine verwirft jede neue Verbindung, die über die physischen Netzwerkkarten hereinkommt, und jetzt antwortet eine App über Tailscale und sonst nirgends. Falls du Docker hinter ufw betreibst, probier einen deiner Ports mal von einem anderen Gerät im selben WLAN aus. Das dauert eine Minute.

## Backups

Ich halte mich an die 3-2-1-Regel, es gibt also drei Kopien auf zwei Arten von Speicher, und eine davon liegt woanders. Syncthing hält meine Dateien auf dem Pi und auf meinem PC gleich, und eine verschlüsselte Kopie geht an einen Cloud-Anbieter, der sie nicht lesen kann.

Zwei Details sind dabei wichtiger als die Regel, finde ich. Eine laufende Datenbank kann man nicht einfach kopieren, weil sich ihre Dateien währenddessen ändern und die Kopie kaputt ankommt. Deshalb wird `containers/` nie direkt synchronisiert, sondern nur ein Schnappschuss davon. Und Synchronisieren allein ist noch kein Backup, weil eine Datei, die ich auf der einen Seite lösche, auch auf der anderen verschwindet, und deshalb sollte man die Dateiversionierung einschalten.

Eine Wiederherstellung aus dem Archiv habe ich auch gemacht, und die ist im Video.

## Eine Website dazu

Im August 2026 ist diese Seite auf denselben Pi gezogen, und sie muss öffentlich sein, während alles daneben privat bleibt. Sie geht über einen Cloudflare Tunnel nach draußen, der sich ebenfalls von innen verbindet, also gibt es weiterhin keinen offenen Port. Der Webserver läuft ohne Root auf einem schreibgeschützten Dateisystem, und aus seinem Netz führt kein Weg hinaus, er erreicht also weder das Internet noch den Pi noch eine andere App. Wenn jemand darin eine Lücke fände, gäbe es dort nicht viel zu tun.

## Zum Nachbauen

Mein eigenes Setup ist von Hand gewachsen, und ich wollte eine Version, die auch andere installieren können. [Das Repo](https://github.com/spaceadler/homelab) hat dieselbe Struktur, und seit Oktober gibt es darin ein `install.sh`, das ein frisches Debian oder Ubuntu vorbereitet, nach den gewünschten Apps fragt und sie startet. Das Skript hat eine KI geschrieben. Es setzt auch die Firewall-Regel von oben und erzeugt für jede Installation neue Passwörter und Schlüssel, weil manche Projekte einen Standardwert wie `CHANGE_ME` mitliefern, und ein Geheimnis, das in der Dokumentation steht, ist keins.

Einen Kompromiss gibt es, von dem ich weiß. Drei Überwachungstools können den Docker-Socket benutzen, um anzuzeigen, was läuft, und wer diesen Socket hat, kann Docker steuern. Man kann sie weglassen, und auf der [Seite zur Sicherheit](https://github.com/spaceadler/homelab/blob/main/docs/security.md) (auf Englisch) steht das zusammen mit dem Rest des Modells.

## adlerOS

Nach einem Jahr hatte ich 30 Apps mit 30 verschiedenen Oberflächen. Systeme wie umbrelOS lösen das, indem sie gleich das ganze Betriebssystem sind, und ich wollte meins behalten und nur eine Schicht obendrauf setzen. Daraus ist [adlerOS](https://github.com/spaceadler/adleros) geworden, ein Desktop im Browser-Tab, der die Fotos aus Immich, die Dokumente aus Paperless und die Musik aus Navidrome an einem Ort zeigt. Version 1.0 ist am 20. November 2026 erschienen.

Den gesamten Code hat Claude geschrieben. Von mir kommen die Idee, die Regeln und die Entscheidungen, und das Homelab darunter ist meine eigene Arbeit.

Die wichtigste Regel war, dass nichts davon abhängen darf. adlerOS holt sich seine Daten aus den Apps, ich kann es also jederzeit anhalten, und sie laufen weiter. Es hat auch kein Root und keinen Zugriff auf Docker. Wenn man auf Update drückt, schreibt adlerOS nur eine Anfrage in eine Warteschlange, und ein kleiner Helfer außerhalb des Containers führt sie aus, falls sie auf [einer festen Liste von Aktionen](https://github.com/spaceadler/homelab/blob/main/scripts/agent/actions.json) steht. Selbst wenn jemand den Desktop übernehmen würde, könnte er auf dem Server also nicht ausführen, was er will.

## Wenn du auch eins bauen willst

Fang mit zwei Apps an, die du wirklich benutzen würdest, und mach für die das Netzwerk und das Backup richtig, denn die anderen 28 funktionieren genauso. Alles, was man dafür braucht, liegt im [Repo](https://github.com/spaceadler/homelab), und du kannst das Skript benutzen oder die Ordner von Hand durchgehen.

Ich habe auch ein Video dazu gemacht (auf Englisch), darüber, wie ich überhaupt dazu gekommen bin und was passiert ist, als ich meine Daten zurückholen wollte. Es kommt bald [auf meinem YouTube-Kanal](https://www.youtube.com/@spaceadler).
