import Foundation

/// Writes diagnostics to ~/Library/Logs/KeynoteWebpage.log.
/// Each kind of message is only written when it changes, so the log stays short.
enum Log {
    static let url: URL = {
        let dir = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("KeynoteWebpage.log")
    }()

    private static var last: [String: String] = [:]
    private static let fmt: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "HH:mm:ss"; return f
    }()

    /// Logs `message` under `topic` only if it differs from the last message for that topic.
    static func change(_ topic: String, _ message: String) {
        guard last[topic] != message else { return }
        last[topic] = message
        write("[\(topic)] \(message)")
    }

    static func write(_ line: String) {
        let text = "\(fmt.string(from: Date()))  \(line)\n"
        guard let data = text.data(using: .utf8) else { return }
        if let h = try? FileHandle(forWritingTo: url) {
            h.seekToEndOfFile(); h.write(data); try? h.close()
        } else {
            try? data.write(to: url)
        }
    }
}
