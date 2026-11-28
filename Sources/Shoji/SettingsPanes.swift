import GlassDockKit
import MissionViewKit
import ServiceManagement
import SwiftUI

// Option+Tab はウィンドウ一覧と Dock の切り替えのどちらか一方だけを使う
enum OptionTabOwner: String, CaseIterable, Identifiable {
    case missionView, glassDock, none
    var id: String { rawValue }
    var label: String {
        switch self {
        case .missionView: loc("ウィンドウ一覧")
        case .glassDock: loc("Dock の切り替え")
        case .none: loc("使わない")
        }
    }
}

struct MissionViewPane: View {
    @ObservedObject var settings = MissionViewSettings.shared
    let glassDock: GlassDockFeature?
    @State private var owner = OptionTabOwner.none

    var body: some View {
        SettingsCard(title: loc("トラックパッドのジェスチャー"), footer: loc("macOS の Mission Control と同じ指の本数で動きます（今は%@）。オフにすると macOS 標準の Mission Control に戻ります。", MissionViewFeature.gestureFingers)) {
            SettingsSwitch(loc("上下のスワイプで開く・閉じる"), isOn: $settings.fourFinger)
            if settings.fourFinger {
                SettingsDivider()
                SettingsSwitch(loc("閉じているときの下スワイプで手前のウィンドウを最小化"), isOn: $settings.minimizeOnSwipeDown)
                SettingsDivider()
                SettingsSwitch(loc("スワイプで開いたときに Dock を表示"), isOn: $settings.showDockOnGesture)
                if glassDock != nil {
                    SettingsDivider()
                    SettingsLink(loc("Dock の配置と自動的に隠す設定"), pane: "general")
                }
            }
        }
        SettingsCard(title: "Option+Tab", footer: loc("同じキーを取り合わないよう、どちらか一方だけが動きます。")) {
            SettingsRow(loc("Option+Tab で開くもの")) {
                Picker("", selection: Binding(get: { owner }, set: setOwner)) {
                    ForEach(OptionTabOwner.allCases.filter { $0 != .glassDock || glassDock != nil }) { Text($0.label).tag($0) }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .fixedSize()
            }
        }
        SettingsCard(title: loc("操作")) {
            SettingsSwitch(loc("2本指の横スクロールでデスクトップを切り替え"), isOn: $settings.scrollSwitchesDesktop)
        }
        SettingsCard(title: loc("ウィンドウの移動"), footer: MissionViewFeature.capabilitySummary) {
            SettingsLink(loc("アクセシビリティと画面収録の権限"), pane: "permissions")
        }
        .onAppear(perform: syncOwner)
        .onReceive(NotificationCenter.default.publisher(for: MissionViewSettings.didChange)) { _ in syncOwner() }
    }

    private func syncOwner() {
        owner = settings.optionTab ? .missionView : glassDock?.windowSwitcherEnabled == true ? .glassDock : .none
    }

    private func setOwner(_ o: OptionTabOwner) {
        owner = o
        glassDock?.windowSwitcherEnabled = o == .glassDock
        settings.optionTab = o == .missionView
    }
}

struct ShojiGeneralPane: View {
    let features: [(name: String, running: Bool)]
    @State private var launchAtLogin = LoginItem.isEnabled
    @State private var needsApproval = LoginItem.needsApproval
    @State private var loginError: String?

    var body: some View {
        SettingsCard(title: loc("起動"), footer: loginError) {
            SettingsSwitch(loc("ログイン時に起動"), isOn: Binding(get: { launchAtLogin }, set: { on in
                loginError = LoginItem.set(on)
                launchAtLogin = LoginItem.isEnabled
                needsApproval = LoginItem.needsApproval
            }))
            if needsApproval {
                SettingsDivider()
                SettingsRow(loc("システム設定での許可が必要です")) {
                    Button(loc("開く")) { SMAppService.openSystemSettingsLoginItems() }
                }
            }
        }
        SettingsCard(title: loc("機能"), footer: loc("単体アプリが起動しているあいだは、その機能を Shoji では止めて取り合いを避けます。")) {
            ForEach(Array(features.enumerated()), id: \.offset) { i, f in
                if i > 0 { SettingsDivider() }
                SettingsRow(f.name) {
                    Label(f.running ? loc("Shoji で動作中") : loc("単体アプリが動作中のため停止中"),
                          systemImage: f.running ? "checkmark.circle.fill" : "pause.circle.fill")
                        .foregroundStyle(f.running ? .green : .orange)
                }
            }
        }
        SettingsCard(title: loc("権限")) {
            SettingsLink(loc("アクセシビリティ・画面収録などの権限"), pane: "permissions")
        }
        UpdateCard()
        // メニューバーの項目が隠れて開けないときでも、ここから終了できるように
        SettingsCard(title: loc("終了"), footer: loc("Shoji を終了すると、標準の Dock に戻ります。")) {
            SettingsRow(loc("Shoji を終了")) {
                Button(loc("終了")) { NSApp.terminate(nil) }.buttonStyle(.glass)
            }
        }
    }
}

struct UpdateCard: View {
    @Bindable private var updates = UpdateController.shared

    var body: some View {
        SettingsCard(title: loc("アップデート"), footer: UpdateController.isConfigured
                     ? loc("新しいバージョンは GitHub のリリースから取得し、署名を検証してから適用します。")
                     : loc("このビルドにはアップデート用の署名鍵が含まれていないため、自動アップデートは無効です。")) {
            SettingsRow(loc("バージョン")) { Text(UpdateController.version).foregroundStyle(.secondary).monospacedDigit() }
            if UpdateController.isConfigured {
                SettingsDivider()
                SettingsSwitch(loc("アップデートを自動的に確認"), isOn: $updates.automaticallyChecks)
                SettingsDivider()
                SettingsRow(loc("今すぐ確認")) {
                    Button(loc("アップデートを確認…")) { updates.checkForUpdates() }.buttonStyle(.glass)
                }
            }
        }
    }
}
