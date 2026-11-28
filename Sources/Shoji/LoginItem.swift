import AppKit
import ServiceManagement

// ログイン時の起動。異常終了したら launchd が起動し直す（KeepAlive）。普通に終了したときは起動し直さない
enum LoginItem {
    static let service = SMAppService.agent(plistName: "com.ryuto.Shoji.agent.plist")

    static var isEnabled: Bool { service.status == .enabled }
    static var needsApproval: Bool { service.status == .requiresApproval }

    // 失敗したら理由を返す
    @discardableResult
    static func set(_ on: Bool) -> String? {
        do {
            if on {
                try service.register()
            } else {
                // launchd から起動した Shoji は、ジョブを外すと一緒に終了させられることがある。標準 Dock が隠れたまま
                // Shoji だけ消えないよう、代わりの Shoji を先に起動しておく（前の Shoji が残れば、代わりの方が身を引く）
                if ProcessInfo.processInfo.environment["XPC_SERVICE_NAME"] == "com.ryuto.Shoji.agent" { launchReplacement() }
                try service.unregister()
            }
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    private static func launchReplacement() {
        let config = NSWorkspace.OpenConfiguration()
        config.createsNewApplicationInstance = true
        config.arguments = ["--relaunch"]
        NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: config)
    }
}
