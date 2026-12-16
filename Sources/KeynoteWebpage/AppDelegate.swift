import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem!
    private var timer: Timer?

    private var enabled = true
    private var screenChoice: ScreenChoice = .auto

    private var lastSlideKey: String?
    private var slide: SlideInfo?
    /// Panels stay alive across slides (keyed by URL + position) so pages keep their state
    /// when you go back to a slide. "Reload Pages" clears them.
    private var panels: [String: WebPanel] = [:]
    private var visibleKeys: Set<String> = []
    private var fullScreenPlay = false

    // MARK: - Lifecycle

    func applicationDidFinishLaunching(_ notification: Notification) {
        Log.write("---- KeynoteWebpage started; Keynote: \(KeynoteBridge.targetDescription)")
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            if let icon = Bundle.main.image(forResource: "MenuBarIcon") {
                icon.isTemplate = true                    // tinted for light/dark menu bars
                icon.size = NSSize(width: 18, height: 18)
                icon.accessibilityDescription = "KeynoteWebpage"
                button.image = icon
            } else {
                button.image = NSImage(systemSymbolName: "globe", accessibilityDescription: "KeynoteWebpage")
            }
        }
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        timer = Timer.scheduledTimer(withTimeInterval: 0.35, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    // MARK: - Main loop

    private func tick() {
        guard enabled else { hideAll(); return }
        guard let key = KeynoteBridge.playingSlideKey() else {
            Log.change("state", KeynoteBridge.runningApp == nil ? "Keynote not found"
                       : "not playing" + (KeynoteBridge.lastError.map { " (error: \($0))" } ?? ""))
            lastSlideKey = nil
            slide = nil
            hideAll()
            return
        }
        Log.change("state", "playing: \(key)")

        if key != lastSlideKey || slide == nil {      // retry if the last read failed
            lastSlideKey = key
            slide = KeynoteBridge.currentSlideInfo()
            if let slide {
                let list = slide.objects.map { "\($0.url.absoluteString) at \(Int($0.rect.minX)),\(Int($0.rect.minY)) \(Int($0.rect.width))x\(Int($0.rect.height))" }
                Log.change("slide", "\(key): slide \(Int(slide.slideSize.width))x\(Int(slide.slideSize.height)), \(slide.objects.count) web object(s) \(list)")
            } else {
                Log.change("slide", "\(key): could not read slide (error: \(KeynoteBridge.lastError ?? "none"))")
            }
        }

        guard let slide, !slide.objects.isEmpty else { hideAll(); return }

        fullScreenPlay = SlideLocator.isFullScreenPlay()
        if fullScreenPlay {
            Log.change("mode", "full-screen play")
        } else {
            Log.change("mode", "play in window")
        }

        guard let area = SlideLocator.slideshowArea(choice: screenChoice, slideSize: slide.slideSize) else {
            Log.change("area", "no slideshow window found. Keynote windows: \(SlideLocator.debugWindows())")
            hideAll()
            return
        }
        Log.change("area", "slideshow area \(area) — Keynote windows: \(SlideLocator.debugWindows())")

        var nowVisible: Set<String> = []
        for obj in slide.objects {
            let k = "\(obj.url.absoluteString)|\(obj.transparent ? "T" : "O")|\(Int(obj.rect.minX)),\(Int(obj.rect.minY)),\(Int(obj.rect.width)),\(Int(obj.rect.height))"
            let panel: WebPanel
            if let existing = panels[k] {
                panel = existing
            } else {
                panel = WebPanel(url: obj.url, transparent: obj.transparent)
                panels[k] = panel
            }
            let frame = SlideLocator.screenRect(for: obj.rect, slideSize: slide.slideSize, in: area)
            if panel.frame != frame { panel.setFrame(frame, display: true) }
            // Re-assert every tick: Keynote may re-raise its own window at slide transitions.
            panel.applyLevel()
            panel.orderFrontRegardless()
            Log.change("panel:\(k)", "showing at \(frame), visible=\(panel.isVisible), onActiveSpace=\(panel.isOnActiveSpace), server: \(SlideLocator.debugWindow(number: panel.windowNumber))")
            nowVisible.insert(k)
        }

        for k in visibleKeys.subtracting(nowVisible) { panels[k]?.orderOut(nil) }
        visibleKeys = nowVisible
    }

    private func hideAll() {
        guard !visibleKeys.isEmpty else { return }
        for k in visibleKeys { panels[k]?.orderOut(nil) }
        visibleKeys = []
    }

    // MARK: - Menu

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        let status: String
        if KeynoteBridge.runningApp == nil {
            status = L("status.keynoteNotRunning")
        } else if let err = KeynoteBridge.lastError {
            status = L("status.keynoteError", err)
        } else if lastSlideKey == nil {
            status = L("status.waiting")
        } else {
            let n = slide?.objects.count ?? 0
            status = n == 0 ? L("status.noObjects") : (n == 1 ? L("status.showingOne") : L("status.showingMany", n))
        }
        let s = NSMenuItem(title: status, action: nil, keyEquivalent: "")
        s.isEnabled = false
        menu.addItem(s)
        if KeynoteBridge.runningApp != nil {
            let info = NSMenuItem(title: L("status.using", KeynoteBridge.targetDescription), action: nil, keyEquivalent: "")
            info.isEnabled = false
            menu.addItem(info)
        }
        menu.addItem(.separator())

        let toggle = NSMenuItem(title: L("menu.showWebObjects"), action: #selector(toggleEnabled), keyEquivalent: "")
        toggle.state = enabled ? .on : .off
        toggle.target = self
        menu.addItem(toggle)

        let insert = NSMenuItem(title: L("menu.insert"), action: #selector(insertObject), keyEquivalent: "")
        insert.target = self
        menu.addItem(insert)

        let reload = NSMenuItem(title: L("menu.reload"), action: #selector(reloadPages), keyEquivalent: "")
        reload.target = self
        menu.addItem(reload)

        let test = NSMenuItem(title: L("menu.test"), action: #selector(testOverlay), keyEquivalent: "")
        test.target = self
        menu.addItem(test)

        let log = NSMenuItem(title: L("menu.openLog"), action: #selector(openLog), keyEquivalent: "")
        log.target = self
        menu.addItem(log)

        // Screen picker
        let screenMenu = NSMenu()
        let auto = NSMenuItem(title: L("menu.screenAutomatic"), action: #selector(pickScreen(_:)), keyEquivalent: "")
        auto.target = self
        auto.representedObject = nil
        auto.state = screenChoice == .auto ? .on : .off
        screenMenu.addItem(auto)
        for screen in NSScreen.screens {
            guard let id = SlideLocator.displayID(of: screen) else { continue }
            let item = NSMenuItem(title: screen.localizedName, action: #selector(pickScreen(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = NSNumber(value: id)
            item.state = screenChoice == .screen(id) ? .on : .off
            screenMenu.addItem(item)
        }
        let screenItem = NSMenuItem(title: L("menu.slideshowScreen"), action: nil, keyEquivalent: "")
        screenItem.submenu = screenMenu
        menu.addItem(screenItem)

        menu.addItem(.separator())
        let quit = NSMenuItem(title: L("menu.quit"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(quit)
    }

    private var testPanel: WebPanel?

    /// Shows a page in the middle of the main screen without Keynote, to check panels can appear at all.
    @objc private func testOverlay() {
        guard let screen = NSScreen.main ?? NSScreen.screens.first,
              let url = URL(string: "https://example.com") else { return }
        let p = WebPanel(url: url, transparent: false)
        let f = screen.frame
        p.setFrame(NSRect(x: f.midX - 300, y: f.midY - 200, width: 600, height: 400), display: true)
        p.orderFrontRegardless()
        testPanel = p
        Log.write("[test] test overlay shown at \(p.frame), visible=\(p.isVisible)")
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
            self?.testPanel?.orderOut(nil)
            self?.testPanel = nil
        }
    }

    @objc private func openLog() {
        if !FileManager.default.fileExists(atPath: Log.url.path) { Log.write("log started") }
        NSWorkspace.shared.open(Log.url)
    }

    @objc private func toggleEnabled() {
        enabled.toggle()
        if !enabled { hideAll() }
    }

    @objc private func pickScreen(_ sender: NSMenuItem) {
        if let n = sender.representedObject as? NSNumber {
            screenChoice = .screen(n.uint32Value)
        } else {
            screenChoice = .auto
        }
    }

    @objc private func reloadPages() {
        for p in panels.values { p.orderOut(nil); p.close() }
        panels = [:]
        visibleKeys = []
        lastSlideKey = nil      // force a fresh read of the slide
    }

    @objc private func insertObject() {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = L("insert.title")
        alert.informativeText = L("insert.message")
        let field = NSTextField(frame: NSRect(x: 0, y: 30, width: 320, height: 24))
        let transparentBox = NSButton(checkboxWithTitle: L("insert.transparent"),
                                      target: nil, action: nil)
        transparentBox.frame = NSRect(x: 0, y: 0, width: 320, height: 22)
        let accessory = NSView(frame: NSRect(x: 0, y: 0, width: 320, height: 56))
        accessory.addSubview(field)
        accessory.addSubview(transparentBox)
        field.placeholderString = "https://example.com"
        // Pre-fill from the clipboard if it holds a web address.
        if let clip = NSPasteboard.general.string(forType: .string)?.trimmingCharacters(in: .whitespacesAndNewlines),
           !clip.contains("\n"), (clip.lowercased().hasPrefix("http") || (clip.contains(".") && !clip.contains(" "))) {
            field.stringValue = clip
        }
        alert.accessoryView = accessory
        alert.addButton(withTitle: L("insert.button"))
        alert.addButton(withTitle: L("common.cancel"))
        alert.window.initialFirstResponder = field
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        let url = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !url.isEmpty else { return }
        if let err = KeynoteBridge.insertPlaceholder(url: url, transparent: transparentBox.state == .on) {
            let e = NSAlert()
            e.messageText = L("insert.failedTitle")
            e.informativeText = err + "\n\n" + L("insert.failedHelp")
            e.runModal()
        }
    }
}
