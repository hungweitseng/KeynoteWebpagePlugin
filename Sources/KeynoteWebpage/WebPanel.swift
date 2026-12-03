import AppKit
import WebKit

/// Draws an arrow pointer at the mouse position. Keynote hides the system pointer during
/// full-screen play (unless a Keynote setting is on), which would leave you clicking blind
/// on the web page. When the system pointer is also visible, this one sits exactly under it.
final class PointerOverlay: NSView {
    var point: NSPoint? {
        didSet { if point != oldValue { needsDisplay = true } }
    }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }   // never steal clicks

    override func draw(_ dirtyRect: NSRect) {
        guard let p = point else { return }
        let cursor = NSCursor.arrow
        let img = cursor.image
        let hot = cursor.hotSpot                 // measured from the image's top-left
        let origin = NSPoint(x: p.x - hot.x, y: p.y - (img.size.height - hot.y))
        img.draw(at: origin, from: .zero, operation: .sourceOver, fraction: 1)
    }
}

/// A borderless, always-on-top panel holding a live web page.
/// It never activates KeynoteWebpage, so Keynote stays the frontmost app and keeps your clicker.
final class WebPanel: NSPanel {
    let webView: WKWebView
    let url: URL
    let transparent: Bool
    private let pointer = PointerOverlay()
    private var pointerTimer: Timer?

    init(url: URL, transparent: Bool) {
        self.url = url
        self.transparent = transparent

        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()          // keeps logins/cookies between runs
        config.mediaTypesRequiringUserActionForPlayback = []
        if transparent {
            // Clear the page's own html/body background so the slide shows through.
            // Elements the site paints explicitly (panels, cards) keep their colors.
            let js = """
            (function(){
              var s = document.createElement('style');
              s.textContent = 'html, body { background: transparent !important; background-color: transparent !important; }';
              (document.head || document.documentElement).appendChild(s);
            })();
            """
            config.userContentController.addUserScript(
                WKUserScript(source: js, injectionTime: .atDocumentEnd, forMainFrameOnly: true))
        }
        webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        if transparent {
            webView.setValue(false, forKey: "drawsBackground")
        }

        super.init(contentRect: NSRect(x: 0, y: 0, width: 400, height: 300),
                   styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: false)

        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        // NOTE: don't set isFloatingPanel — it silently resets the level to "floating" (3),
        // which is below Keynote 16's slideshow windows (layer 9).
        applyLevel()
        hidesOnDeactivate = false
        becomesKeyOnlyIfNeeded = true
        hasShadow = false
        isOpaque = !transparent
        backgroundColor = transparent ? .clear : .white
        isReleasedWhenClosed = false

        // Web view fills the panel; the pointer overlay sits on top of it.
        let container = NSView()
        webView.translatesAutoresizingMaskIntoConstraints = true
        webView.autoresizingMask = [.width, .height]
        pointer.autoresizingMask = [.width, .height]
        container.addSubview(webView)
        container.addSubview(pointer)
        contentView = container
        webView.frame = container.bounds
        pointer.frame = container.bounds

        webView.load(URLRequest(url: url))

        // Follow the mouse ~60 times a second while visible (works during drags too).
        pointerTimer = Timer(timeInterval: 1.0 / 60, repeats: true) { [weak self] _ in
            self?.updatePointer()
        }
        RunLoop.main.add(pointerTimer!, forMode: .common)
    }

    private func updatePointer() {
        guard isVisible, let content = contentView else { pointer.point = nil; return }
        let mouse = NSEvent.mouseLocation                     // screen coordinates
        guard frame.contains(mouse) else { pointer.point = nil; return }
        let inWindow = convertPoint(fromScreen: mouse)
        pointer.point = pointer.convert(content.convert(inWindow, from: nil), from: content)
    }

    /// Above Keynote's slideshow (layer 9). Screen-saver level is 1000.
    func applyLevel() {
        if level != .screenSaver { level = .screenSaver }
    }

    override var canBecomeKey: Bool { true }     // so text fields on the page can take typing
    override var canBecomeMain: Bool { false }

    override func close() {
        pointerTimer?.invalidate()
        pointerTimer = nil
        super.close()
    }

    func reload() { webView.load(URLRequest(url: url)) }

    /// Clicker / presenter-remote keys go to Keynote even while the page has focus.
    /// Arrow keys and space stay with the page so you can scroll it.
    override func sendEvent(_ event: NSEvent) {
        if event.type == .keyDown {
            switch event.keyCode {
            case 121:            // Page Down
                handBack { KeynoteBridge.showNext() }; return
            case 116:            // Page Up
                handBack { KeynoteBridge.showPrevious() }; return
            case 53:             // Escape
                handBack { KeynoteBridge.stopShow() }; return
            default: break
            }
        }
        super.sendEvent(event)
    }

    private func handBack(_ action: () -> Void) {
        resignKey()
        KeynoteBridge.runningApp?.activate(options: [])
        action()
    }
}
