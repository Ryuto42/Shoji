import Foundation

// 日本語の文字列をそのままキーにして、Shoji.strings から訳を引く（見つからなければ既定のテーブル）
nonisolated func loc(_ key: String) -> String {
    let own = Bundle.main.localizedString(forKey: key, value: key, table: "Shoji")
    return own != key ? own : Bundle.main.localizedString(forKey: key, value: key, table: nil)
}

nonisolated func loc(_ key: String, _ args: CVarArg...) -> String {
    String(format: loc(key), locale: Locale.current, arguments: args)
}
