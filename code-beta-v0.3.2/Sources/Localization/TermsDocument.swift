import Foundation

/// 使用条款的取文入口。正文放在 `TermsText.swift`（14 种语言），这里只负责拼版本号和状态。
/// 换正文：改 `TermsText`，并把 `TermsText.version` 一起改掉，已同意的用户会自动被要求重新确认。
enum TermsDocument {
    /// 当前条款版本号
    static var version: String { TermsText.version }

    /// 条款页顶部那行版本信息
    static func notice(_ language: AppLanguage) -> String {
        "v\(TermsText.version) · \(TermsText.effectiveDate)"
    }

    /// 正文段落
    static func paragraphs(_ language: AppLanguage) -> [String] {
        if let text = TermsText.byLanguage[language.rawValue] { return text }
        if let fallback = TermsText.byLanguage["en"] { return fallback }
        return TermsText.byLanguage["zh-Hans"] ?? []
    }
}

/// 记录用户同意了哪一版条款。版本号变了就等于没同意过。
final class TermsStore: ObservableObject {
    static let shared = TermsStore()

    private static let key = "app.terms.acceptedVersion"

    @Published var acceptedVersion: String? {
        didSet {
            UserDefaults.standard.set(acceptedVersion, forKey: Self.key)
        }
    }

    private init() {
        acceptedVersion = UserDefaults.standard.string(forKey: Self.key)
    }

    var hasAcceptedCurrent: Bool { acceptedVersion == TermsDocument.version }

    func accept() {
        acceptedVersion = TermsDocument.version
    }

    func reset() {
        acceptedVersion = nil
    }
}
