import Foundation

// 起動したまま落ちたかを覚えておき、3 分以内に 3 回落ちたら安全モードで起動する
public enum LaunchGuard {
    private static let runningKey = "shoji.running", crashesKey = "shoji.recentCrashes"

    public static func begin(defaults d: UserDefaults = .standard, now: Double = Date().timeIntervalSince1970) -> Bool {
        var crashes = (d.array(forKey: crashesKey) as? [Double] ?? []).filter { now - $0 < 180 }
        if d.bool(forKey: runningKey) { crashes.append(now) }
        let safe = crashes.count >= 3
        d.set(safe ? [] : crashes, forKey: crashesKey)
        d.set(true, forKey: runningKey)
        return safe
    }

    public static func end(defaults d: UserDefaults = .standard) {
        d.set(false, forKey: runningKey)
    }
}
