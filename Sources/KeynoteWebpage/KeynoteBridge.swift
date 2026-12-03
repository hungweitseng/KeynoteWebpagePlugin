import AppKit

/// One web object found on the current slide, in slide coordinates (points, top-left origin).
struct WebObject: Equatable {
    var url: URL
    var rect: CGRect
    var transparent: Bool = false
}

/// What is on the slide that Keynote is currently playing.
struct SlideInfo: Equatable {
    var slideSize: CGSize
    var objects: [WebObject]
}

/// Talks to Keynote through AppleScript. Needs the Automation permission
/// ("KeynoteWebpage would like to control Keynote") the first time it runs.
enum KeynoteBridge {
    /// Older Keynote versions use "com.apple.iWork.Keynote"; newer ones may use another ID,
    /// so we match any running app whose ID or name says Keynote.
    static var runningApp: NSRunningApplication? {
        let candidates = NSWorkspace.shared.runningApplications.filter { app in
            guard !app.isTerminated,
                  app.activationPolicy == .regular,          // a real app with a Dock icon, not a helper
                  let url = app.bundleURL, url.pathExtension == "app" else { return false }
            let id = app.bundleIdentifier?.lowercased() ?? ""
            let looksLikeKeynote = id.hasSuffix(".keynote") || app.localizedName == "Keynote"
            return looksLikeKeynote && isScriptable(url)
        }
        if let active = candidates.first(where: { $0.isActive }) { return active }
        // Several copies running: prefer the newest version.
        return candidates.max { version(of: $0).lexicographicallyPrecedes(version(of: $1)) }
    }

    /// True if the app ships an AppleScript dictionary.
    private static func isScriptable(_ url: URL) -> Bool {
        guard let info = Bundle(url: url)?.infoDictionary else { return false }
        if info["OSAScriptingDefinition"] != nil { return true }
        if let b = info["NSAppleScriptEnabled"] as? Bool { return b }
        if let s = info["NSAppleScriptEnabled"] as? String { return s.lowercased() == "yes" || s == "1" }
        return false
    }

    static func version(of app: NSRunningApplication) -> [Int] {
        guard let url = app.bundleURL,
              let v = Bundle(url: url)?.infoDictionary?["CFBundleShortVersionString"] as? String else { return [] }
        return v.split(separator: ".").compactMap { Int($0) }
    }

    /// AppleScript target for the running copy, by its own app ID (Keynote 16 and older
    /// versions use different IDs). Targeting by ID loads Keynote's scripting terms reliably.
    private static var target: String? {
        guard let id = runningApp?.bundleIdentifier else { return nil }
        return "application id \"\(id)\""
    }

    /// Scripts are written against __KEYNOTE__ and compiled once per Keynote location.
    private static var compiled: [String: NSAppleScript] = [:]

    private static func script(_ template: String) -> NSAppleScript? {
        guard let target else { return nil }
        let src = template.replacingOccurrences(of: "__KEYNOTE__", with: target)
        if let s = compiled[src] { return s }
        guard let s = NSAppleScript(source: src) else { return nil }
        compiled[src] = s
        return s
    }

    // MARK: - Scripts

    /// Cheap query run every tick: is a slideshow playing, and which slide?
    private static let stateSource = """
    tell __KEYNOTE__
        if (count of documents) is 0 then return "OFF"
        if not playing then return "OFF"
        try
            set d to front document
            return (name of d) & tab & ((slide number of current slide of d) as text)
        on error
            return "OFF"
        end try
    end tell
    """

    /// Detailed query run only when the slide changes.
    /// Output lines:
    ///   SIZE <tab> w <tab> h
    ///   OBJ  <tab> url <tab> x <tab> y <tab> w <tab> h
    ///   NOTE <tab> url            (from presenter notes: fills the whole slide)
    private static let detailSource = """
    on webTag(t)
        try
            set t to t as text
        on error
            return ""
        end try
        repeat with p in paragraphs of t
            set p to p as text
            if p starts with "web:" then
                return p
            end if
        end repeat
        return ""
    end webTag

    on emitItem(obj, tagText)
        tell __KEYNOTE__
            set pos to position of obj
            set w to width of obj
            set h to height of obj
        end tell
        return "OBJ" & tab & tagText & tab & ((item 1 of pos) as integer as text) & tab & ((item 2 of pos) as integer as text) & tab & (w as integer as text) & tab & (h as integer as text) & linefeed
    end emitItem

    tell __KEYNOTE__
        if (count of documents) is 0 then return ""
        set d to front document
        set s to current slide of d
        set out to "SIZE" & tab & ((width of d) as integer as text) & tab & ((height of d) as integer as text) & linefeed

        repeat with obj in (every shape of s)
            try
                set tg to my webTag(object text of obj)
                if tg is not "" then set out to out & my emitItem(obj, tg)
            end try
        end repeat

        repeat with obj in (every text item of s)
            try
                set tg to my webTag(object text of obj)
                if tg is not "" then set out to out & my emitItem(obj, tg)
            end try
        end repeat

        repeat with obj in (every image of s)
            try
                set tg to my webTag(description of obj)
                if tg is not "" then set out to out & my emitItem(obj, tg)
            end try
        end repeat

        try
            set tg to my webTag(presenter notes of s)
            if tg is not "" then set out to out & "NOTE" & tab & tg & linefeed
        end try

        return out
    end tell
    """


    // MARK: - Queries

    /// Returns nil when no slideshow is playing; otherwise a key that changes whenever the slide changes.
    static func playingSlideKey() -> String? {
        guard let sc = script(stateSource) else { return nil }
        guard let out = run(sc), out != "OFF", !out.isEmpty else { return nil }
        return out
    }

    static func currentSlideInfo() -> SlideInfo? {
        guard let sc = script(detailSource), let out = run(sc), !out.isEmpty else { return nil }
        var size = CGSize(width: 1920, height: 1080)
        var objects: [WebObject] = []

        for line in out.split(whereSeparator: \.isNewline) {
            let f = line.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
            guard let kind = f.first else { continue }
            switch kind {
            case "SIZE" where f.count >= 3:
                if let w = Double(f[1]), let h = Double(f[2]), w > 0, h > 0 {
                    size = CGSize(width: w, height: h)
                }
            case "OBJ" where f.count >= 6:
                if let tag = parseTag(f[1]),
                   let x = Double(f[2]), let y = Double(f[3]),
                   let w = Double(f[4]), let h = Double(f[5]), w > 0, h > 0 {
                    objects.append(WebObject(url: tag.url, rect: CGRect(x: x, y: y, width: w, height: h),
                                             transparent: tag.transparent))
                }
            case "NOTE" where f.count >= 2:
                if let tag = parseTag(f[1]) {
                    objects.append(WebObject(url: tag.url, rect: CGRect(origin: .zero, size: size),
                                             transparent: tag.transparent))
                }
            default:
                break
            }
        }
        // SIZE is always the first line, so NOTE rects above already use the real slide size.
        return SlideInfo(slideSize: size, objects: objects)
    }

    /// "web: example.com/page transparent" -> (https://example.com/page, transparent: true)
    /// Words after the address are options; currently only "transparent".
    static func parseTag(_ tag: String) -> (url: URL, transparent: Bool)? {
        var s = tag.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.lowercased().hasPrefix("web:") { s = String(s.dropFirst(4)) }
        let words = s.split(whereSeparator: { $0.isWhitespace }).map(String.init)
        guard var address = words.first else { return nil }
        let options = Set(words.dropFirst().map { $0.lowercased() })
        if !address.contains("://") { address = "https://" + address }
        guard let url = URL(string: address) else { return nil }
        return (url, options.contains("transparent"))
    }

    // MARK: - Commands

    static func showNext()     { runTemplate("tell __KEYNOTE__ to show next") }
    static func showPrevious() { runTemplate("tell __KEYNOTE__ to show previous") }
    static func stopShow()     { runTemplate("tell __KEYNOTE__ to stop front document") }

    /// Adds a placeholder shape tagged with the URL to the selected slide (edit mode).
    @discardableResult
    static func insertPlaceholder(url: String, transparent: Bool) -> String? {
        let tagText = url + (transparent ? " transparent" : "")
        let escaped = tagText.replacingOccurrences(of: "\\", with: "\\\\")
                         .replacingOccurrences(of: "\"", with: "\\\"")
        let src = """
        tell __KEYNOTE__
            if (count of documents) is 0 then error "No presentation is open in Keynote. Open your deck first, select a slide, then try again."
            if playing then error "Stop the slideshow first, select a slide, then try again."
            activate
            set d to front document
            set w to width of d
            set h to height of d
            tell current slide of d
                -- A text box (no fill) with the address in black, so it is easy to see and
                -- edit on the slide. Its size and position mark where the page appears.
                set sh to make new text item with properties {object text:"web: \(escaped)"}
                set width of sh to (w * 0.6) as integer
                set height of sh to (h * 0.6) as integer
                set position of sh to {(w * 0.2) as integer, (h * 0.2) as integer}
                try
                    set color of object text of sh to {0, 0, 0}
                end try
                try
                    set size of object text of sh to 20
                end try
            end tell
        end tell
        return "ok"
        """
        guard runningApp != nil else { return "Keynote is not running. Open your deck in Keynote first." }
        guard let insertScript = script(src) else { return "Could not compile script" }
        var err: NSDictionary?
        _ = insertScript.executeAndReturnError(&err)
        if let err {
            let msg = (err[NSAppleScript.errorMessage] as? String) ?? "\(err)"
            return msg + "\n\n(Target: \(targetDescription))"
        }
        return nil
    }

    /// For error messages and the menu: which app we are talking to.
    static var targetDescription: String {
        guard let app = runningApp else { return "none found" }
        let v = version(of: app).map(String.init).joined(separator: ".")
        return "\(app.localizedName ?? "?") \(v), \(app.bundleIdentifier ?? "?"), \(app.bundleURL?.path ?? "?")"
    }

    // MARK: - Plumbing

    private static func runTemplate(_ template: String) {
        if let s = script(template) { _ = run(s) }
    }

    private static func run(_ script: NSAppleScript) -> String? {
        var err: NSDictionary?
        let result = script.executeAndReturnError(&err)
        if let err {
            lastError = (err[NSAppleScript.errorMessage] as? String) ?? "\(err)"
            return nil
        }
        lastError = nil
        return result.stringValue
    }

    static private(set) var lastError: String?
}
