import AppKit
import OSLog

// 不具合の報告用。ウィンドウの題名や書類名はログに残していないので、そのまま貼れる
enum Diagnostics {
    static func report(running: [(String, Bool)], capabilities: String) -> String {
        let info = Bundle.main.infoDictionary
        var lines = [
            "Shoji \(info?["CFBundleShortVersionString"] as? String ?? "?") (\(info?["CFBundleVersion"] as? String ?? "?"))",
            "macOS \(ProcessInfo.processInfo.operatingSystemVersionString)",
            loc("アクセシビリティ: %@、画面収録: %@", "\(AXIsProcessTrusted())", "\(CGPreflightScreenCaptureAccess())"),
            loc("機能: %@", running.map { "\($0.0)=\($0.1 ? loc("動作中") : loc("停止中"))" }.joined(separator: loc("、"))),
            capabilities,
            "",
            loc("--- 直近 30 分のログ"),
        ]
        lines += recentLogs()
        return lines.joined(separator: "\n")
    }

    private static func recentLogs() -> [String] {
        guard let store = try? OSLogStore(scope: .currentProcessIdentifier) else { return [loc("（ログを読めませんでした）")] }
        let start = store.position(date: Date().addingTimeInterval(-30 * 60))
        let predicate = NSPredicate(format: "subsystem == %@", Bundle.main.bundleIdentifier ?? "")
        guard let entries = try? store.getEntries(at: start, matching: predicate) else { return [loc("（ログを読めませんでした）")] }
        return entries.compactMap { $0 as? OSLogEntryLog }.suffix(500).map {
            "\($0.date.formatted(date: .omitted, time: .standard)) [\($0.category)] \($0.composedMessage)"
        }
    }
}
