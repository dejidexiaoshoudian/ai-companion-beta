import SwiftUI

/// 支持的 14 种语言
enum AppLanguage: String, CaseIterable, Identifiable {
    case en = "en"
    case zhHans = "zh-Hans"
    case ja = "ja"
    case ko = "ko"
    case es = "es"
    case fr = "fr"
    case de = "de"
    case ru = "ru"
    case pt = "pt"
    case it = "it"
    case hi = "hi"
    case th = "th"
    case vi = "vi"
    case tr = "tr"

    var id: String { rawValue }

    /// 用该语言自己的写法显示，方便不懂英文的人一眼认出
    var nativeName: String {
        switch self {
        case .zhHans: return "简体中文"
        case .en: return "English"
        case .ja: return "日本語"
        case .ko: return "한국어"
        case .es: return "Español"
        case .fr: return "Français"
        case .de: return "Deutsch"
        case .ru: return "Русский"
        case .pt: return "Português"
        case .it: return "Italiano"
        case .hi: return "हिन्दी"
        case .th: return "ไทย"
        case .vi: return "Tiếng Việt"
        case .tr: return "Türkçe"
        }
    }

    /// 给模型用的语言名（用英文名，模型识别最稳）
    var modelLanguageName: String {
        switch self {
        case .zhHans: return "Simplified Chinese"
        case .en: return "English"
        case .ja: return "Japanese"
        case .ko: return "Korean"
        case .es: return "Spanish"
        case .fr: return "French"
        case .de: return "German"
        case .ru: return "Russian"
        case .pt: return "Portuguese"
        case .it: return "Italian"
        case .hi: return "Hindi"
        case .th: return "Thai"
        case .vi: return "Vietnamese"
        case .tr: return "Turkish"
        }
    }

    /// 现在没有从右往左的语言（阿拉伯语已去掉），留个开关方便以后加
    var isRightToLeft: Bool { false }
}

/// 当前语言。改动会立即持久化，并触发界面重绘。
final class LanguageStore: ObservableObject {
    static let shared = LanguageStore()

    private static let key = "app.language"
    private static let chosenKey = "app.language.chosen"

    @Published var current: AppLanguage {
        didSet {
            UserDefaults.standard.set(current.rawValue, forKey: Self.key)
        }
    }

    /// 用户是否已经选过语言（决定是否还显示首次的语言选择页）
    @Published var hasChosen: Bool {
        didSet {
            UserDefaults.standard.set(hasChosen, forKey: Self.chosenKey)
        }
    }

    /// 首次启动时在语言选择页里点中、但还没按「继续」的语言
    @Published var pending: AppLanguage?

    private init() {
        let saved = UserDefaults.standard.string(forKey: Self.key)
        current = saved.flatMap(AppLanguage.init(rawValue:)) ?? .en
        hasChosen = UserDefaults.standard.bool(forKey: Self.chosenKey)
    }

    /// 语言页里点一下就立刻用该语言预览整个页面（还不算选定）
    func preview(_ language: AppLanguage) {
        pending = language
        current = language
    }

    /// 按「继续」：把预览中的语言正式定下来
    func commit() {
        choose(pending ?? current)
        pending = nil
    }

    func choose(_ language: AppLanguage) {
        current = language
        hasChosen = true
    }
}

/// 取一条本地化文案。缺该语言时退回英文，再退回中文。
func T(_ key: String) -> String {
    L10nTable.lookup(key, language: LanguageStore.shared.current)
}

enum L10nTable {
    /// 三份语言包合并后的总表：key -> 语言代码 -> 文案
    static let all: [String: [String: String]] = {
        var merged: [String: [String: String]] = [:]
        for pack in [Pack1.table, Pack2.table, Pack3.table, Pack4.table, Pack5.table] {
            for (key, row) in pack {
                merged[key] = (merged[key] ?? [:]).merging(row) { _, new in new }
            }
        }
        return merged
    }()

    static func lookup(_ key: String, language: AppLanguage) -> String {
        if let row = all[key] {
            if let s = row[language.rawValue] { return s }
            if let s = row["en"] { return s }
            if let s = row["zh-Hans"] { return s }
        }
        return key
    }
}
