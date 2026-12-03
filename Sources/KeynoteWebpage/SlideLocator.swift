import AppKit

/// Which screen the audience slideshow is on.
enum ScreenChoice: Equatable {
    case auto
    case screen(CGDirectDisplayID)
}

/// Finds where Keynote is drawing the slide, in AppKit screen coordinates (bottom-left origin).
enum SlideLocator {

    /// Window bounds use CoreGraphics global coordinates (top-left origin of the primary screen).
    private struct KWindow { let bounds: CGRect; let layer: Int }

    static func displayID(of screen: NSScreen) -> CGDirectDisplayID? {
        (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value
    }

    private static var primaryHeight: CGFloat {
        NSScreen.screens.first?.frame.height ?? 0
    }

    /// NSScreen frame -> CG global rect
    private static func cgRect(of screen: NSScreen) -> CGRect {
        let f = screen.frame
        return CGRect(x: f.minX, y: primaryHeight - f.maxY, width: f.width, height: f.height)
    }

    /// CG global rect -> AppKit rect
    static func appKitRect(fromCG r: CGRect) -> CGRect {
        CGRect(x: r.minX, y: primaryHeight - r.maxY, width: r.width, height: r.height)
    }

    private static func keynoteWindows(pid: pid_t) -> [KWindow] {
        let opts: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let info = CGWindowListCopyWindowInfo(opts, kCGNullWindowID) as? [[String: Any]] else { return [] }
        var result: [KWindow] = []
        for w in info {   // front-to-back order
            guard (w[kCGWindowOwnerPID as String] as? pid_t) == pid,
                  let bd = w[kCGWindowBounds as String] as? [String: Any],
                  let b = CGRect(dictionaryRepresentation: bd as CFDictionary),
                  b.width > 200, b.height > 150 else { continue }
            let layer = (w[kCGWindowLayer as String] as? Int) ?? 0
            result.append(KWindow(bounds: b, layer: layer))
        }
        return result
    }

    /// For the log: every on-screen Keynote window with its layer and bounds (CG coordinates).
    static func debugWindows() -> String {
        guard let app = KeynoteBridge.runningApp else { return "Keynote not found" }
        let ws = keynoteWindows(pid: app.processIdentifier)
        if ws.isEmpty { return "none" }
        let screens = NSScreen.screens.map { "\($0.localizedName) \(cgRect(of: $0))" }.joined(separator: "; ")
        return ws.map { "layer \($0.layer) \($0.bounds)" }.joined(separator: ", ") + " | screens: " + screens
    }

    /// For the log: how the window server sees one of our panels.
    static func debugWindow(number: Int) -> String {
        guard let info = CGWindowListCopyWindowInfo([.optionIncludingWindow], CGWindowID(number)) as? [[String: Any]],
              let w = info.first else { return "not in window list" }
        let layer = (w[kCGWindowLayer as String] as? Int) ?? -1
        let onscreen = (w[kCGWindowIsOnscreen as String] as? Bool) ?? false
        let alpha = (w[kCGWindowAlpha as String] as? Double) ?? -1
        return "layer \(layer), onscreen=\(onscreen), alpha=\(alpha)"
    }

    private static func approxEqual(_ a: CGRect, _ b: CGRect) -> Bool {
        abs(a.minX - b.minX) < 3 && abs(a.minY - b.minY) < 3 &&
        abs(a.width - b.width) < 3 && abs(a.height - b.height) < 3
    }

    /// True when Keynote is playing full screen. Keynote 16 then hides every other app's
    /// windows, so overlays can't be seen; the user needs Play > In Window instead.
    static func isFullScreenPlay() -> Bool {
        guard let app = KeynoteBridge.runningApp else { return false }
        let windows = keynoteWindows(pid: app.processIdentifier)
        return NSScreen.screens.contains { screen in
            let r = cgRect(of: screen)
            return windows.contains { $0.layer != 0 && approxEqual($0.bounds, r) }
        }
    }

    /// The rectangle (AppKit coords) Keynote's slideshow occupies, before letterboxing.
    static func slideshowArea(choice: ScreenChoice, slideSize: CGSize) -> CGRect? {
        if case .screen(let id) = choice,
           let s = NSScreen.screens.first(where: { displayID(of: $0) == id }) {
            return s.frame
        }
        guard let app = KeynoteBridge.runningApp else { return nil }
        let windows = keynoteWindows(pid: app.processIdentifier)

        // 1. Play > In Window: the slideshow window is the largest normal window whose
        //    content area has the slide's shape. (The presenter display and the editing
        //    window have other shapes.) Try with and without a standard title bar.
        let slideAspect = slideSize.width / slideSize.height
        var best: (rect: CGRect, area: CGFloat)?
        for w in windows where w.layer == 0 {
            for titleBar in [CGFloat(28), 0] {
                var r = appKitRect(fromCG: w.bounds)
                r.size.height -= titleBar
                guard r.height > 100 else { continue }
                let diff = abs(r.width / r.height - slideAspect) / slideAspect
                if diff < 0.03 {
                    let area = r.width * r.height
                    if best == nil || area > best!.area { best = (r, area) }
                }
            }
        }
        if let best { return best.rect }

        // 2. Full-screen play (overlays will be hidden by Keynote 16, but keep the math right).
        var fullScreens: [NSScreen] = []
        for screen in NSScreen.screens {
            let r = cgRect(of: screen)
            if windows.contains(where: { approxEqual($0.bounds, r) }) { fullScreens.append(screen) }
        }
        if fullScreens.count == 1 { return fullScreens[0].frame }
        if fullScreens.count > 1 {
            return (fullScreens.first(where: { $0 != NSScreen.screens.first }) ?? fullScreens[0]).frame
        }

        // 3. Last resort: the frontmost normal Keynote window.
        if let w = windows.first(where: { $0.layer == 0 }) {
            var r = appKitRect(fromCG: w.bounds)
            r.size.height -= 28
            return r
        }
        return nil
    }

    /// Fit the slide (aspect-preserving, centered) into the area, then map a slide-space rect onto screen.
    static func screenRect(for slideRect: CGRect, slideSize: CGSize, in area: CGRect) -> CGRect {
        let scale = min(area.width / slideSize.width, area.height / slideSize.height)
        let drawnW = slideSize.width * scale, drawnH = slideSize.height * scale
        let originX = area.minX + (area.width - drawnW) / 2
        let topY = area.maxY - (area.height - drawnH) / 2      // top edge of the slide in AppKit coords
        return CGRect(x: originX + slideRect.minX * scale,
                      y: topY - (slideRect.minY + slideRect.height) * scale,
                      width: slideRect.width * scale,
                      height: slideRect.height * scale).integral
    }
}
