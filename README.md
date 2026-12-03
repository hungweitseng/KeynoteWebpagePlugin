# KeynoteWebpage — live web pages on Keynote slides

KeynoteWebpage is a small menu-bar app that works the way Poll Everywhere does with Keynote.
You put a placeholder box on a slide and tag it with a URL. While the slideshow plays,
KeynoteWebpage floats a live, clickable web page exactly over that box. When you leave the
slide, the page goes away.

## Build

Requires macOS 13+ and Xcode or the Command Line Tools (`xcode-select --install`).

```bash
cd KeynoteWebpage
./build.sh
open KeynoteWebpage.app
```

The KeynoteWebpage icon (a screen with a globe) appears in the menu bar. To work on the code in Xcode, open `Package.swift`.

## One-time setup

1. **Automation permission.** The first time KeynoteWebpage talks to Keynote, macOS asks
   "KeynoteWebpage wants to control Keynote". Click **OK**. If you missed it, turn it on under
   System Settings → Privacy & Security → Automation → KeynoteWebpage → Keynote.
2. **Full screen or In Window.** Pages are drawn above Keynote's slideshow in both normal
   full-screen play and **Play ▸ In Window**. If a page ever fails to appear in full
   screen, try Play ▸ In Window and enlarge the window. KeynoteWebpage finds the
   slideshow window by its shape.

## Putting a web page on a slide

Use any of these:

- **Menu:** KeynoteWebpage menu → *Insert Web Object on Current Slide…*, then type a URL.
  This adds a box tagged `web: <url>`. Move and resize it to where the page should be.
- **Shape or text box:** make one whose text starts with `web:`, for example
  `web: https://www.ece.ucr.edu`. The `https://` is optional.
- **Image:** use a screenshot of the page as the placeholder, so the slide still looks
  right if KeynoteWebpage isn't running. Put `web: <url>` in the image's description
  (Format → Image → Description).
- **Presenter notes:** a line `web: <url>` fills the **whole slide** with the page.

A slide can hold several web objects.

### Transparent background

Add the word `transparent` after the address, for example
`web: https://example.com transparent`, or tick **Transparent background** in the insert
dialog. KeynoteWebpage clears the page's own background so your slide shows through.
Parts the site paints itself, like panels, cards and toolbars, keep their colors, so
how much shows through depends on the site. JupyterLab, for example, paints most of
its interface and stays largely opaque.

**Transparent background** is ticked by default in the insert dialog. The inserted
placeholder is a text box with no fill, showing the address in black, so it's easy
to find and edit. On pages with a clear background, that black address text shows
through the page during the show. If that bothers you, set the text color to
match the slide, or shrink the text.

## Presenting

Play the slideshow. On a tagged slide, the page appears over the placeholder:

- **Mouse:** click links, scroll, and fill in forms right on the slide. Keynote hides the
  mouse pointer during full-screen play, so KeynoteWebpage draws its own pointer while
  the mouse is over a web page. To see the pointer everywhere on your slides, turn on
  Keynote ▸ Settings ▸ Slideshow ▸ "Show pointer when using the mouse or trackpad."
- **Clicker / Page Up / Page Down / Esc:** these always go to Keynote, even after you
  have clicked into the page.
- **Arrow keys and Space:** once you click into a page, these scroll the page. Use the
  clicker, Page Down, or click outside the page to go back to driving Keynote.
- **Page state:** pages stay loaded for the whole session, so going back to a slide
  shows the page as you left it. *Reload Pages* in the menu starts them fresh.
- **Logins:** cookies are saved, so a site you log into stays logged in.

**Multiple displays:** KeynoteWebpage guesses which screen shows the slideshow (with Presenter
Display on, it picks the secondary screen). If it guesses wrong, choose one under
*Slideshow Screen* in the menu.

## Test checklist (please run through this once)

1. Build and launch. The globe icon appears, and the menu says "Waiting for a slideshow".
2. Open a deck and use *Insert Web Object…* with `example.com`. A box tagged
   `web: https://example.com` appears on the selected slide.
3. Play the slideshow on the laptop screen alone. The page should appear exactly over
   the box. Check that it's lined up, then click a link.
4. Advance with the clicker or arrow keys. The page disappears. Go back and it reappears.
5. Click into the page, then press Page Down. Keynote should advance.
6. Press Esc to end the show. The page disappears.
7. Connect a projector or second display with Presenter Display on and repeat step 3.
   If the page lands on the wrong screen, use *Slideshow Screen*.
8. Optional: try Keynote's **Play in Window** mode.

If something is off, tell me what you see, especially for step 3 (is the page offset?
the wrong size? not showing at all?) and the status line at the top of the menu.

## Known limits

- Objects inside a **group** aren't detected. Ungroup the placeholder.
- **Rotation** is ignored. The page is drawn as an upright rectangle.
- **Build animations** on the placeholder are ignored. The page shows as soon as the
  slide does.
- In **Play in Window** mode, the position assumes a standard title bar, so it may be a
  few points off.
- The page sits on top of the slide, so Keynote objects layered *above* the placeholder
  are covered.

## How it works

`KeynoteBridge.swift` asks Keynote over AppleScript, about three times a second,
whether a show is playing and which slide is showing. When the slide changes, it reads
the slide size and every shape, text box, image, and presenter-notes line tagged
`web:`. `SlideLocator.swift` finds the slideshow window, fits the slide into it the same
way Keynote letterboxes it, and maps each placeholder's slide coordinates to screen
coordinates. `WebPanel.swift` is a borderless WebKit panel at shielding-window level
that never activates KeynoteWebpage, so Keynote stays frontmost and keeps your clicker.
