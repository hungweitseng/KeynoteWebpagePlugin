<!-- translated-from: 2a61ce67e40d7748 -->
<!-- LANGUAGES:START -->
[English](README.md) · [繁體中文](README.zh-TW.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · **Deutsch**
<!-- LANGUAGES:END -->

# KeynoteWebpage — Live-Webseiten auf Keynote-Folien

KeynoteWebpage ist eine kleine App für die macOS-Menüleiste, die live und anklickbare
Webseiten auf deine Keynote-Folien bringt. Du markierst eine Stelle auf einer Folie mit einem
Platzhalter, der eine Webadresse trägt. Während die Präsentation läuft, zeigt KeynoteWebpage
genau dort die echte Seite an, und sie verschwindet, sobald du die Folie verlässt.

## Installation

**Download:** Öffne `Release/KeynoteWebpage.dmg` und ziehe KeynoteWebpage in den Ordner
„Programme“.

**Oder selbst bauen.** Du brauchst macOS 13 oder neuer und Xcode oder die Command Line Tools
(`xcode-select --install`):

```bash
git clone https://github.com/hungweitseng/KeynoteWebpagePlugin.git
cd KeynoteWebpagePlugin
./build.sh
open KeynoteWebpage.app
```

Das KeynoteWebpage-Symbol, ein Bildschirm mit einem Globus, erscheint in der Menüleiste. Um
den Code in Xcode zu bearbeiten, öffne `Package.swift`.

**Steuerung von Keynote erlauben.** Wenn KeynoteWebpage zum ersten Mal mit Keynote
kommuniziert, fragt macOS, ob KeynoteWebpage Keynote steuern darf. Klicke auf **OK**. Falls
du es verpasst hast, schalte es unter Systemeinstellungen → Datenschutz & Sicherheit →
Automation → KeynoteWebpage → Keynote ein.

## Eine Webseite auf eine Folie bringen

Verwende eine dieser Möglichkeiten:

- **Menü:** Wähle im KeynoteWebpage-Menü *Webobjekt auf aktueller Folie einfügen …* und gib
  eine Adresse ein. Es wird ein Feld mit `web: <Adresse>` eingefügt. Verschiebe es und passe
  seine Größe an die Stelle an, an der die Seite erscheinen soll.
- **Form oder Textfeld:** Erstelle eines, dessen Text mit `web:` beginnt, zum Beispiel
  `web: https://www.ece.ucr.edu`. Das `https://` ist optional.
- **Bild:** Verwende einen Screenshot der Seite als Platzhalter, damit die Folie auch ohne
  KeynoteWebpage richtig aussieht. Trage `web: <Adresse>` in die Bildbeschreibung ein
  (Format → Bild → Beschreibung).
- **Moderatornotizen:** Eine Zeile `web: <Adresse>` füllt die **ganze Folie** mit der Seite.

Eine Folie kann mehrere Webseiten enthalten.

### Transparenter Hintergrund

Füge das Wort `transparent` hinter der Adresse hinzu, etwa
`web: https://example.com transparent`, oder aktiviere *Transparenter Hintergrund* im
Einfügedialog. Der eigene Hintergrund der Seite wird entfernt, sodass deine Folie
durchscheint. Teile, die die Website selbst zeichnet, etwa Bereiche und Symbolleisten,
behalten ihre Farben – wie viel durchscheint, hängt also von der Website ab.

Ein über das Menü eingefügtes transparentes Feld wird unsichtbar gemacht (Deckkraft 0),
damit es nicht durch die Seite hindurch zu sehen ist. Um es später auszuwählen, klicke auf
seine Position oder drücke ⌘A auf der Folie. Um es wieder zu sehen, erhöhe seine Deckkraft
unter Format → Stil.

## Präsentieren

Starte die Präsentation wie gewohnt, im Vollbild oder mit Wiedergabe → Im Fenster. Auf einer
markierten Folie erscheint die Seite über ihrem Platzhalter.

- **Maus:** Klicke Links an, scrolle und fülle Formulare direkt auf der Folie aus. Keynote
  blendet den Zeiger bei der Vollbildwiedergabe aus, daher zeichnet KeynoteWebpage über
  Webseiten einen eigenen Zeiger. Um den Zeiger auf allen Folien zu sehen, aktiviere
  Keynote → Einstellungen → Präsentation → „Zeiger bei Verwendung von Maus oder Trackpad
  anzeigen“.
- **Presenter, Bild auf, Bild ab und Esc** steuern immer Keynote, auch nachdem du in eine
  Seite geklickt hast.
- **Pfeiltasten und Leertaste** scrollen die Seite, sobald du hineingeklickt hast. Verwende
  den Presenter oder Bild ab, um weiterzugehen.
- **Seiten bleiben geladen**, solange die App läuft. Kehrst du zu einer Folie zurück, siehst
  du die Seite so, wie du sie verlassen hast. *Seiten neu laden* im Menü setzt sie zurück.
- **Anmeldungen werden gespeichert**, sodass du bei einer Website angemeldet bleibst.
- **Mehrere Bildschirme:** KeynoteWebpage erkennt, auf welchem Bildschirm die Präsentation
  läuft. Liegt es falsch, wähle den Bildschirm unter *Bildschirm für Präsentation* im Menü.

## Sprachen

Die App folgt der Sprache deines Mac: English, 繁體中文, 简体中文, 日本語, 한국어, Español,
Français und Deutsch. Um sie in einer anderen Sprache als der deines Mac zu verwenden, wähle
unter Systemeinstellungen → Allgemein → Sprache & Region → Apps eine Sprache für
KeynoteWebpage.

Dieses README und die Texte der App werden automatisch übersetzt. Wenn sich `README.md` oder
`Localization/en.lproj` auf `main` ändert, führt eine GitHub Action
(`.github/workflows/translate.yml`) `scripts/translate.py` aus. Das Skript aktualisiert mit
der Claude API nur, was sich geändert hat, und committet das Ergebnis. Dafür wird ein
Repository-Secret namens `ANTHROPIC_API_KEY` benötigt. Du kannst es auch selbst ausführen:

```bash
ANTHROPIC_API_KEY=... python3 scripts/translate.py
```

Um eine Sprache hinzuzufügen, ergänze sie in `LANGS` in `scripts/translate.py` und führe das
Skript mit `--force` aus. `build.sh` nimmt jeden Ordner in `Localization/` in die App auf.
Manuelle Korrekturen an einem übersetzten App-Text bleiben erhalten, bis sich der englische
Text ändert.

## Fehlerbehebung

- Die erste Zeile des Menüs zeigt, was KeynoteWebpage erkennt: ob eine Präsentation läuft und
  wie viele Webseiten auf der aktuellen Folie sind.
- *Overlay testen* zeigt 5 Sekunden lang eine Beispielseite in der Mitte des Bildschirms, um
  zu prüfen, ob KeynoteWebpage über anderen Apps zeichnen kann.
- *Protokoll öffnen* öffnet `~/Library/Logs/KeynoteWebpage.log`. Dort wird jeder Schritt
  festgehalten: die Präsentation, die gefundenen Platzhalter, das Präsentationsfenster und wo
  jede Seite platziert wurde.

## Bekannte Einschränkungen

- Platzhalter in einer **Gruppe** werden nicht erkannt. Hebe die Gruppierung auf.
- **Drehung** wird ignoriert. Die Seite ist immer ein aufrechtes Rechteck.
- **Animationen** des Platzhalters werden ignoriert. Die Seite erscheint, sobald die Folie
  erscheint.
- Bei Wiedergabe → Im Fenster kann die Seite je nach Titelleiste des Fensters um einige
  Punkte versetzt sein.
- Die Seite verdeckt alles, was auf der Folie über dem Platzhalter liegt.

## Funktionsweise

`KeynoteBridge.swift` fragt Keynote per AppleScript etwa dreimal pro Sekunde, ob eine
Präsentation läuft und welche Folie angezeigt wird. Wechselt die Folie, liest es die
Foliengröße sowie jede Form, jedes Textfeld, jedes Bild und jede Zeile der Moderatornotizen
mit `web:`. `SlideLocator.swift` findet das Präsentationsfenster, passt die Folie so ein, wie
Keynote es tut, und rechnet die Position jedes Platzhalters in Bildschirmkoordinaten um.
`WebPanel.swift` ist ein randloses WebKit-Fenster, das über der Präsentation schwebt, ohne
den Fokus zu übernehmen, sodass Keynote weiterhin auf deinen Presenter reagiert.
