<!-- LANGUAGES:START -->
**English** · [繁體中文](README.zh-TW.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md)
<!-- LANGUAGES:END -->

# KeynoteWebpage — live web pages on Keynote slides

KeynoteWebpage is a small macOS menu-bar app that puts live, clickable web pages on your
Keynote slides. You mark a spot on a slide with a placeholder tagged with a web address.
While the slideshow plays, KeynoteWebpage shows the real page right over that spot, and
it disappears when you leave the slide.

## Install

**Download:** open `Release/KeynoteWebpage.dmg` and drag KeynoteWebpage into Applications.

**Or build it yourself.** You need macOS 13 or later and Xcode or the Command Line Tools
(`xcode-select --install`):

```bash
git clone https://github.com/hungweitseng/KeynoteWebpagePlugin.git
cd KeynoteWebpagePlugin
./build.sh
open KeynoteWebpage.app
```

The KeynoteWebpage icon, a screen with a globe, appears in the menu bar. To work on the
code in Xcode, open `Package.swift`.

**Allow it to control Keynote.** The first time KeynoteWebpage talks to Keynote, macOS
asks whether KeynoteWebpage may control Keynote. Click **OK**. If you missed it, turn it on
in System Settings → Privacy & Security → Automation → KeynoteWebpage → Keynote.

## Put a web page on a slide

Use any of these:

- **Menu:** choose *Insert Web Object on Current Slide…* from the KeynoteWebpage menu and
  type an address. This adds a box tagged `web: <address>`. Move and resize it to where
  the page should appear.
- **Shape or text box:** make one whose text starts with `web:`, for example
  `web: https://www.ece.ucr.edu`. The `https://` is optional.
- **Image:** use a screenshot of the page as the placeholder, so the slide still looks
  right without KeynoteWebpage. Put `web: <address>` in the image's description
  (Format → Image → Description).
- **Presenter notes:** a line `web: <address>` fills the **whole slide** with the page.

A slide can hold several web pages.

### Transparent background

Add the word `transparent` after the address, as in `web: https://example.com transparent`,
or tick **Transparent background** in the insert dialog. The page's own background is
cleared so your slide shows through. Parts the site draws itself, such as panels and
toolbars, keep their colors, so how much shows through depends on the site.

A transparent box inserted from the menu is made invisible (opacity 0) so it doesn't
show through the page. To select it later, click where it is or press ⌘A on the slide.
To see it again, raise its opacity in Format → Style.

## Present

Play the slideshow as usual, full screen or with Play → In Window. On a tagged slide the
page appears over its placeholder.

- **Mouse:** click links, scroll and fill in forms right on the slide. Keynote hides the
  pointer in full-screen play, so KeynoteWebpage draws its own pointer over web pages.
  To see the pointer on every slide, turn on Keynote → Settings → Slideshow →
  "Show pointer when using the mouse or trackpad".
- **Clicker, Page Up, Page Down and Esc** always control Keynote, even after you click
  into a page.
- **Arrow keys and Space** scroll the page once you click into it. Use the clicker or
  Page Down to move on.
- **Pages stay loaded** for the session, so going back to a slide shows the page as you
  left it. *Reload Pages* in the menu starts them fresh.
- **Sign-ins are remembered**, so a site you log into once stays logged in.
- **Multiple displays:** KeynoteWebpage works out which screen shows the slideshow. If it
  picks the wrong one, choose the screen under *Slideshow Screen* in the menu.

## Languages

The app follows your Mac's language: English, 繁體中文, 简体中文, 日本語, 한국어,
Español, Français and Deutsch. To run it in another language than your Mac, choose one
for KeynoteWebpage in System Settings → General → Language & Region → Applications.

This README and the app's text are translated automatically. When `README.md` or
`Localization/en.lproj` changes on `main`, a GitHub Action
(`.github/workflows/translate.yml`) runs `scripts/translate.py`, which uses the Claude API
to update only what changed, and commits the results. It needs a repository secret named
`ANTHROPIC_API_KEY`. You can also run it yourself:

```bash
ANTHROPIC_API_KEY=... python3 scripts/translate.py
```

To add a language, add it to `LANGS` in `scripts/translate.py` and run the script with
`--force`. `build.sh` includes every folder in `Localization/` in the app. Corrections to
a translated app string are kept until its English text changes.

## Troubleshooting

- The first line of the menu shows what KeynoteWebpage sees: whether a slideshow is
  playing and how many web pages are on the current slide.
- *Test Overlay* shows a sample page in the middle of the screen for 5 seconds, to check
  that KeynoteWebpage can draw over other apps.
- *Open Log* opens `~/Library/Logs/KeynoteWebpage.log`, which records each step: the
  slideshow, the placeholders found, the slideshow window and where each page was placed.

## Known limits

- Placeholders inside a **group** aren't found. Ungroup them.
- **Rotation** is ignored. The page is always an upright rectangle.
- **Build animations** on the placeholder are ignored. The page shows as soon as the
  slide does.
- In Play → In Window, the page may be a few points off, depending on the window's
  title bar.
- The page covers anything layered above the placeholder on the slide.

## How it works

`KeynoteBridge.swift` asks Keynote through AppleScript, about three times a second,
whether a slideshow is playing and which slide is showing. When the slide changes, it
reads the slide size and every shape, text box, image and presenter-notes line tagged
`web:`. `SlideLocator.swift` finds the slideshow window, fits the slide into it the way
Keynote does, and converts each placeholder's position to screen coordinates.
`WebPanel.swift` is a borderless WebKit window that floats above the slideshow without
taking focus, so Keynote keeps responding to your clicker.
