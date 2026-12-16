import Foundation

/// Looks up a user-facing string in Contents/Resources/<language>.lproj/Localizable.strings.
/// macOS picks the language from System Settings → General → Language & Region
/// (or the per-app language setting), falling back to English.
///
///     L("menu.reload")                 // "Reload Pages"
///     L("status.showingMany", 3)       // "Playing — showing 3 web objects"
func L(_ key: String, _ args: CVarArg...) -> String {
    let format = NSLocalizedString(key, bundle: .main, comment: "")
    return args.isEmpty ? format : String(format: format, locale: Locale.current, arguments: args)
}
