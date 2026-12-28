+++
title = "spacebudget: mein erstes komplettes Programm"
date = 2026-12-01T20:32:00Z
summary = "Ein Budget-Tracker mit Töpfen für das Terminal, in Python geschrieben: zwei große Funktionen voller verschachtelter if/else, eine Geldformatierung, die am Ende überall steckte, und viel Pseudocode vorneweg."
tags = ["Mission", "Python"]
+++

spacebudget ist das erste Programm, das ich je veröffentlicht habe. Mein Quiz für AP CSP kam davor, aber das habe ich geschrieben, um eine Anforderung zu erfüllen, und das hier war das erste, das ich nur gebaut habe, um Programmieren zu lernen. Selbst benutzt habe ich es nie wirklich, aber es ist voll benutzbar.

Geschrieben habe ich es im Sommer 2024, ungefähr im Juli oder August, ein paar Monate nach meiner Prüfung in AP Computer Science Principles, und fertig war es schnell.

Ein paar Monate später wollte ich es auf GitHub haben, und die Version dort ist vom Juni 2025, als ich es mit meinem damaligen Wissen überarbeitet und die alte Historie damit ersetzt habe, aber eine ältere Kopie zeigt, dass die Überarbeitung vor allem die Texte umformuliert hat, also sind die Logik und die Fehler weiter unten die ursprünglichen.

Es ist ein Budget-Tracker für das Terminal: Du teilst dein Geld in benannte Töpfe auf (Miete, Lebensmittel, Sparen, was du willst), trägst Einnahmen und Ausgaben dagegen ein, und alles wird in eine JSON-Datei gespeichert.

Es ist wirklich einfach, und im Rückblick ist es im Grunde ein sehr spartanischer Zustandsautomat: eine Schleife, ein nummeriertes Menü und viele verschachtelte if/else, die entscheiden, was als Nächstes passiert.

## Der Aufbau

Das ganze Programm besteht aus drei Funktionen, plus einer vierten, winzigen, zu der ich noch komme. `main()` ruft einfach die anderen beiden nacheinander auf:

```python {file="spacebudget.py"}
def main():
    data = load_or_create()
    tx_logger(data)
```

Die Daten sind ein einziges Dictionary (meine Version eines Structs), und das fängt leer an: ein Startguthaben, die Töpfe und die Transaktionen.

```python {file="spacebudget.py"}
    data = {
        "starting_balance": 0,
        "buckets": {},
        "transactions": []
    }
```

## Laden oder anlegen

`load_or_create()` versucht, `spacebudget.json` zu öffnen. Beim allerersten Start ist die Datei nicht da, also siehst du als Erstes "file not found", und genau das willst du auch. Danach wird es zu einem kleinen Frage-Spiel: Wie viel Geld willst du insgesamt verfolgen, wie viele Töpfe willst du, wie heißt jeder davon und wie viel kommt jeweils hinein.

Der letzte Teil ist für den Fall, dass du vorher schon irgendein System hattest und es übernehmen willst. Ein Topf kann nicht mehr bekommen, als vom Gesamtbetrag noch übrig ist, ein leerer Name wird zu "All", und sobald alle Töpfe gefüllt sind, wird die Datei geschrieben und das Programm geht weiter.

## Die Hauptschleife

`tx_logger()` ist das Herzstück. Es ist eine `while True`-Schleife, die das Menü ausgibt, eine Zahl in `main_question` einliest und danach verzweigt. Diese Zahl ist der ganze Zustandsautomat.

Die Funktionen, die ich wollte, waren eine Transaktion hinzufügen, alle ansehen, Hilfe und Beenden, und später kamen das Verwalten der Töpfe dazu (anlegen, umbenennen, Kontostände zeigen, Geld zwischen ihnen verschieben, löschen) und das Ändern des Datums einer Transaktion. Jede Option, die etwas ändert, speichert die Datei sofort.

Es gibt zwei Arten von Einträgen. Eine Transaktion ist eine Einnahme oder Ausgabe gegen einen Topf. Ein Log sollte das Gegenstück zu einem Kommentar sein, eine Notiz unter einem Topf, mit Betreff und Text (nach einem Betrag fragt er trotzdem).

## Zuerst Pseudocode

Am lebhaftesten erinnere ich mich daran, dass ich die meiste Zeit gar nicht mit Python verbracht habe. Ich habe Pseudo-Python in Kommentare geschrieben, den Ablauf im Kopf durchgespielt, um sicher zu sein, dass er logisch stimmt, ihn geändert, wenn sich etwas komisch anfühlte, und erst dann den echten Code darunter geschrieben.

Wenn ich festhing, habe ich es in eine wirklich alte Version von ChatGPT kopiert, um wenigstens so etwas wie eine Korrektur zu bekommen.

Ich bin bis ganz nach unten durch die Logik gegangen, bevor ich irgendetwas umgesetzt habe, und habe die überflüssigen Kommentare danach entfernt, aber viele sind noch drin. Das hier ist der Zweig für Ausgaben, mitsamt Kommentaren:

```python {file="spacebudget.py"}
                        if tx_amount > data["buckets"][chosen_tx_bucket]:
                            
                            # if expense is over the bucket amount then allow it but print warning saying that before and after (are you sure)
                            print(f"The amount you inputted (${format_money(tx_amount)}) is higher than what's in the bucket.\n")
                            confirm = input("Are you sure you want to proceed? y/n: ").strip().lower()
                            if confirm != "y":
                                continue
                            
                            # then print "youve gone overboard by $x, create a new transaction from another bucket or update your income."
```

## Die Geldformatierung

Die vierte Funktion ist zwei Zeilen lang, und auf genau die bin ich komischerweise stolz:

```python {file="spacebudget.py"}
def format_money(value):
    return f"{int(value)}" if value == int(value) else f"{value:.2f}"
```

Jeder Betrag kommt über `float()` herein, und Floats werden hässlich ausgegeben: Aus 500 wird `500.0`, und so etwas wie 0.1 + 0.2 wird zu `0.30000000000000004`.

Ich habe `format_money()` hinzugefügt, um so einen Fehler zu beheben (welchen genau, weiß ich ehrlich gesagt nicht mehr), und ab dann habe ich sie überall benutzt, wo ein Dollarbetrag ausgegeben oder gespeichert wird. Ganze Zahlen kommen ohne Nachkommastellen heraus, alles andere mit zwei.

## Noch einmal gelesen

Wenn ich es heute noch einmal lese, springen mir ein paar Fehler ins Auge, und irgendwie liebe ich sie:

- Das Hilfemenü hilft nie. `help_what_exactly != 1 or 2 or 3 or 4 or 5 or 6` ist in Python immer wahr, weil `or 2` für sich allein schon wahr ist, also bekommt jede Auswahl "Invalid input".
- Die Warnung bei zu hohen Ausgaben lässt das Programm abstürzen. Sie gibt `${-format_money(total_balance)}` aus, also ein Minuszeichen vor einem String, und in dem Moment, in dem dein Gesamtbetrag wirklich negativ wird, bekommst du einen `TypeError` statt einer Warnung.
- Ein Topf lässt sich nur löschen, wenn noch Geld drin ist. Der Code zum Löschen steckt in dem `if`, das "bist du sicher?" fragt, also wird ein leerer Topf einfach nie gelöscht.

Das Programm liegt [auf GitHub](https://github.com/spaceadler/spacebudget). Ein Aufräumen im August 2026 hat denselben `or`-Fehler an drei anderen Stellen behoben (`tx_type == "income" or "in"` und Co., wodurch jede Transaktion als Einnahme zählte), aber diese drei sind noch drin.
