import Foundation
import Testing
import ShojiSupport

struct LaunchGuardTests {
    let defaults: UserDefaults

    init() throws {
        let name = "LaunchGuardTests.\(UUID().uuidString)"
        defaults = try #require(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
    }

    @Test func aNormalExitNeverCounts() {
        for i in 0..<5 {
            #expect(!LaunchGuard.begin(defaults: defaults, now: Double(i)))
            LaunchGuard.end(defaults: defaults)
        }
    }

    @Test func threeCrashesInARowEnterSafeMode() {
        #expect(!LaunchGuard.begin(defaults: defaults, now: 0))
        #expect(!LaunchGuard.begin(defaults: defaults, now: 10))
        #expect(!LaunchGuard.begin(defaults: defaults, now: 20))
        #expect(LaunchGuard.begin(defaults: defaults, now: 30))
    }

    @Test func crashesOlderThanThreeMinutesAreForgotten() {
        #expect(!LaunchGuard.begin(defaults: defaults, now: 0))
        #expect(!LaunchGuard.begin(defaults: defaults, now: 10))
        #expect(!LaunchGuard.begin(defaults: defaults, now: 20))
        #expect(!LaunchGuard.begin(defaults: defaults, now: 500))
    }

    @Test func safeModeClearsTheCount() {
        for t in [0.0, 10, 20] { _ = LaunchGuard.begin(defaults: defaults, now: t) }
        #expect(LaunchGuard.begin(defaults: defaults, now: 30))
        LaunchGuard.end(defaults: defaults)
        #expect(!LaunchGuard.begin(defaults: defaults, now: 40))
    }
}
