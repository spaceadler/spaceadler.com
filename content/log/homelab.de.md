+++
title = "Mein selbst gehostetes Homelab"
date = 2026-11-23T19:00:00Z
updated = 2026-12-29
summary = "Ich habe mir einen Raspberry Pi gekauft, um zu lernen, wie Hardware funktioniert, und daraus ist meine eigene private Cloud geworden. So ist sie gewachsen, von einem leeren Ordner bis zu etwa 30 Apps mit einem einzigen Bildschirm obendrauf."
tags = ["Mission", "Linux", "Docker", "IaC"]
+++

Eigentlich wusste ich gar nicht, dass ich eine Cloud haben will. Im September 2025 war mein Sommerjob gerade vorbei, bis zur Uni war es noch ungefähr ein Monat, und mein letztes Gehalt hatte ich zur Seite gelegt, um zu lernen, wie Hardware funktioniert. Also habe ich überlegt, was so ziemlich das Bekannteste an Hardware ist, was man kaufen kann. Es wurden ein Raspberry Pi 4 und eine SSD mit einem Terabyte für ungefähr 190 € (220 $), und erst danach habe ich gefragt, was man damit eigentlich macht. (Das ist die falsche Reihenfolge, ich weiß. Aber wenn ich das Ding habe, finde ich es schon raus, und wenn ich es erst planen muss, fange ich nie an.)

Eine der Antworten war ein Homelab, also im Grunde ein Server zu Hause, auf dem die eigenen Apps laufen. Mir sind diese Videos eingefallen, in denen jemand seine eigene Wikipedia hostet, falls das Internet mal ausfällt, und ich dachte, verdammt, okay, damit wäre wenigstens das Terabyte gerechtfertigt.

## Am Anfang war ein Ordner

Man würde denken, ein Server fängt mit einem Server an, aber meiner hat mit einem leeren Ordner namens `homelab` angefangen, den ich an dem Tag angelegt habe, an dem ich den Pi gekauft habe. Darin sind zwei Ordner wichtig. In `containers/` liegen die Apps und in `storage/` meine Dateien, als ganz normale Ordner, die man einfach aufmachen kann.

Es gibt eine Regel, und die lautet, dass alles, worum es mir leidtun würde, irgendwo in diesem einen Ordner liegt. Meine Fotos sind also einfach Fotos in einem Ordner, und wenn ich mit meiner ganzen Cloud auf einen anderen Computer umziehen will, ziehe ich mit einem Ordner um. Das klingt zu einfach, um viel Zeit hineinzustecken, und ich habe viel Zeit hineingesteckt.

## Eine App ist eine Textdatei

Jede App bekommt ihren eigenen Ordner in `containers/`, und darin liegt eine Textdatei, in der steht, wie man sie startet. Das hier ist eine komplette, für eine Notiz-App namens Memos:

```yaml {file="docker-compose.yml"}
services:
  memos:
    image: neosmemo/memos:stable
    container_name: memos
    restart: unless-stopped
    ports:
      - "5230:5230"
    volumes:
      - ./memos:/var/opt/memos
    environment:
      MEMOS_MODE: prod
      MEMOS_PORT: 5230
```

`image` sagt, was laufen soll, `ports`, an welcher Tür es lauscht, `volumes`, wo es seine Sachen aufhebt (genau hier, im selben Ordner), und `restart` heißt, dass es wieder aufstehen soll, wenn es umfällt, außer ich habe es selbst angehalten. Ein Befehl liest die Datei, lädt herunter, was drinsteht, und startet es.

Das nennt sich Infrastructure as Code, was klingt, als bräuchte man dafür ein Zertifikat, und es ist eine Textdatei. Mir gefällt daran, dass nichts an meinem Server nur in meinem Kopf ist. Wenn man einen Server von Hand einrichtet, ist die einzige Dokumentation das eigene Gedächtnis, und das ist ein schlechter Ort für einen Server.

## Die Rohre

Das war der schwerste Teil, weil alles neu für mich war. Linux, SSH, Docker, ein Computer ohne Bildschirm. Also habe ich nicht gleich Apps gesammelt, sondern erst mal versucht zu verstehen, was passiert, wenn ich auf eine tippe.

Sagen wir, ich bin unterwegs und mache meine Fotos auf. Zuerst geht das durch Tailscale, einen privaten Tunnel, den nur die Geräte benutzen können, die ich hineingelassen habe. Dann muss jemand wissen, wo "Fotos" ist, und das ist Pi-hole, ein Telefonbuch für mein Netzwerk, das nebenbei die Nummern von Werbefirmen verliert. Und dann bin ich beim Pi, aber der hat viele Türen, eine pro App, und nginx steht im Flur und sagt, Fotos, dritte Tür links.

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

Mein Router leitet dafür keinen einzigen Port weiter, weil Tailscale immer nur nach außen wählt. Eine Sonderbehandlung bekommt nur Vaultwarden, weil da meine Passwörter drin sind. Es hört nur auf die Maschine selbst, und Tailscale setzt echtes HTTPS davor.

Am ersten Abend liefen genau zwei Dinge, nginx und ein Dashboard, auf dem nichts zu sehen war. Das hat ein paar Stunden gedauert, und dann habe ich aufgehört, weil ich sicher sein wollte, dass ich Docker richtig verstanden habe, bevor ich mich übernehme. Eine große Katastrophe gab es hier übrigens nicht. Ich habe vorher viel gelesen, und danach war es vor allem Gewöhnung.

## Noch ein Ordner, und noch einer

Wenn die Rohre liegen, ist eine App nur noch ein neuer Ordner mit einer Textdatei drin, also habe ich in den nächsten Wochen welche gesammelt. In Vikunja sind meine Aufgaben, in Immich meine Fotos (die neuen schickt mein Handy von selbst dorthin), in Vaultwarden die Passwörter, Navidrome ist meine Musik, Paperless liest meine Dokumente, damit ich darin suchen kann, und in Gitea liegt mein ganzer Code. Inzwischen sind es ungefähr 30, und bei jeder einzelnen dachte ich, wie habe ich bloß ohne gelebt?

Die beste ist Dawarich, das aufschreibt, wo ich war. Ich habe es einmal eingerichtet und dann vergessen, und Monate später konnte ich nachschauen, wo ich an irgendeinem Dienstag war. Und dann gibt es noch Kiwix mit der Offline-Wikipedia, einem der Gründe, warum ich mit dem Ganzen angefangen habe, und ich mache es kaum auf. Ich meine, wer will schon jeden Tag Wikipedia lesen?

Alle haben mir auch gesagt, dass ich das jetzt ewig warten muss. Ehrlich gesagt richte ich es meistens ein und denke nicht mehr daran. Lange gedauert hat das Einrichten, das waren Wochen und viel mehr, als ich dachte.

## Wenn es brennt

Im selben September wurden in einem Rechenzentrum der Regierung in Südkorea [Batterien aus einem Serverraum geräumt](https://www.korea.kr/briefing/policyBriefingView.do?newsId=156722004), und eine davon hat Feuer gefangen. Verbrannt ist unter anderem ein Cloud-Laufwerk, auf dem Beamte ihre Arbeitsdateien hatten. Darauf lagen [858 Terabyte](https://www.koreajoongangdaily.com/korea/nirs-fire-destroys-governments-cloud-storage-system-no-backups-available/12294122), und es gab kein Backup, weil es dafür zu groß war.

Meins ist ein Terabyte, auf einer SSD, neben einem kleinen Computer, und hat damit genau dasselbe Problem. Dafür gibt es eine Regel, die 3-2-1 heißt, also drei Kopien, auf zwei Arten von Speicher, und eine davon woanders. Meine erste Kopie ist die SSD am Pi. Die zweite ist die Festplatte in meinem PC, und Syncthing hält die beiden so ziemlich seit dem Anfang auf demselben Stand. Die dritte liegt verschlüsselt auf einem Server in irgendeinem Gebäude, das ich nie gesehen habe, und wenn mein Zimmer abbrennt, ist sie die, die zählt.

Eine Datenbank kann man allerdings nicht einfach kopieren, während eine App hineinschreibt. Das ist, als würde man eine Seite fotografieren, auf der gerade noch jemand schreibt. Deshalb wird `containers/` nie direkt synchronisiert. Die Apps werden kurz angehalten, eingepackt und wieder gestartet, und auf die Reise geht die Kopie davon.

Und ein Backup, das man nie ausprobiert hat, ist nur eine Hoffnung. Also habe ich meine Aufgaben-App mit nichts als ihrer Textdatei gestartet, und da waren null Aufgaben drin. Dann habe ich ihr die Daten aus dem Backup gegeben, und alle 491 waren wieder da.

## Aufschreiben

Im Januar 2026 habe ich die ganze Idee auf GitHub gestellt und die README in fünf Tagen ungefähr 50 Mal umgeschrieben. Das Lustige ist, dass sich die Worte ständig geändert haben und die Ordner so ziemlich gleich geblieben sind.

Im August ist diese Website eingezogen, und anders als alles andere in diesem Beitrag kann man sie aus dem Internet erreichen. Sie geht über einen Cloudflare Tunnel raus, der auch nur nach außen wählt, also gibt es immer noch keinen offenen Port und keine Adresse, die auf mein Zuhause zeigt. Ihr nginx sitzt in einem eigenen Netz, das nirgendwohin führt außer zu diesem Tunnel.

Im Oktober hat [das Repo](https://github.com/spaceadler/homelab) dann ein Skript bekommen, `install.sh`, das all das auf einem frischen Debian oder Ubuntu einrichtet. Mein eigenes Homelab habe ich von Hand gebaut, das Skript hat eine KI geschrieben. Es installiert Docker und Tailscale, lässt einen die Apps aussuchen, denkt sich für alles, was eins braucht, ein neues Passwort aus und startet sie. Man kann es jederzeit nochmal laufen lassen, wenn man etwas dazuhaben will, und es löscht dabei nichts.

Falls du das stattdessen von Hand machst, würde ich dich vor einer Sache warnen. Die übliche Firewall auf diesen Systemen ist ufw, und Docker läuft einfach an ihr vorbei. Man sagt ufw, es soll alles blockieren, es behauptet, dass es das tut, und jeder Port, den Docker aufgemacht hat, antwortet trotzdem dem ganzen WLAN. Die Regeln müssen in eine Chain namens `DOCKER-USER`, das ist der eine Platz, den Docker einem lässt, und auch das macht das Skript.

Perfekt ist es nicht. Drei der Überwachungstools dürfen den Socket von Docker lesen, damit sie anzeigen können, was läuft, und wer mit diesem Socket reden kann, kann Docker auch steuern. Im Repo gibt es [eine Seite dazu](https://github.com/spaceadler/homelab/blob/main/docs/security.md) (auf Englisch).

## Ich war so neidisch

Nach einem Jahr hatte ich also 30 Apps, und 30 Apps sehen aus wie 30 verschiedene Websites. Und dann empfiehlt mir YouTube umbrelOS, eine Cloud für zu Hause mit einem einzigen schönen Bildschirm für alles. Es ist fertig, jeder kann es installieren, und ich hatte die ganze Zeit in etwas gesteckt, das es schon gibt. Ich war so neidisch.

Aber es ist ein ganzes Betriebssystem. Ich hätte da einziehen müssen, und ich hatte schon ein Haus. Also wollte ich diesen Bildschirm auf dem, was ich gebaut hatte.

Das ist [adlerOS](https://github.com/spaceadler/adleros). Es hat im Oktober im Homelab-Repo angefangen, bald darauf sein eigenes bekommen und am 20. November Version 1.0 erreicht. Mir ist wichtig, wer hier was gemacht hat. Die Ordner, die Dateien und die Rohre sind von mir, und das habe ich auf die langsame Art gelernt. adlerOS hat Claude geschrieben, und zwar komplett. Ich habe gesagt, was es sein soll und was es nicht darf.

Es läuft in einem Browser-Tab und sieht aus wie ein einziger Computer. Die Fotos darin kommen aus Immich, die Dokumente aus Paperless und die Musik aus Navidrome, und eine Notiz ist eine Datei in einem Ordner in `storage/`, womit wir wieder bei dem wären, was ich als Erstes angelegt habe. Ich schreibe am PC etwas auf, und beim Einkaufen ist es auf meinem Handy, und deshalb ist dieser Tab auf meinem zweiten Bildschirm so gut wie immer offen.

Meine eine Regel war, dass es immer nur obendrauf sitzt. Wenn ich adlerOS anhalte, ist es weg, und alles darunter läuft weiter. Es kommt auch nicht an Docker ran und hat kein Root. Wenn man auf Update drückt, schreibt es eine Anfrage in eine Warteschlange, und ein kleiner Helfer außerhalb davon macht nur das, was auf [einer kurzen Liste](https://github.com/spaceadler/homelab/blob/main/scripts/agent/actions.json) steht.

## Es sind nur Ordner

Ich habe das alles jemandem aus meinem Freundeskreis in einem Café gezeigt, mit einem übrigen PC zu Hause und der Frage, wie man damit anfängt. Also habe ich den Code aufgemacht, weil da, glaube ich, alle etwas Kompliziertes erwarten, und es sind Ordner und Textdateien.

Wenn du das auch willst, lern zuerst, was vier Wörter bedeuten, Docker, Tailscale, Pi-hole und nginx, und fang dann mit zwei Apps an. Nicht mit dreißig.

Und gekauft habe ich das Ding ja, um zu lernen, wie Hardware funktioniert. Es betreibt meine Fotos, meine Musik, meine Passwörter und die Seite, die du gerade liest, und über Hardware hat es mir nichts beigebracht. Also habe ich mir [einen Chip gekauft, der nicht mal ein Programm ausführen kann](https://github.com/spaceadler/UART_TX).
