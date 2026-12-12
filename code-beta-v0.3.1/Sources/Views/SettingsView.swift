import SwiftUI
import AppKit

/// 本地版设置：本机模型、数据位置、语言、使用条款。
/// 没有账号、没有云端配置、没有退出登录。
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var langStore = LanguageStore.shared
    @ObservedObject private var appearance = AppearanceStore.shared

    @State private var showingTerms = false

    /// 和 LocalStore 用同一个目录
    private var dataPath: String {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support")
        return base.appendingPathComponent("AICompanionLite", isDirectory: true).path
    }

    private var languageBinding: Binding<AppLanguage> {
        Binding(
            get: { langStore.current },
            set: { langStore.current = $0 }
        )
    }

    private var appearanceBinding: Binding<AppAppearance> {
        Binding(
            get: { appearance.current },
            set: { appearance.current = $0 }
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(T("settings.appearance")) {
                    Picker(selection: appearanceBinding) {
                        ForEach(AppAppearance.allCases) { mode in
                            Text(T(mode.titleKey)).tag(mode)
                        }
                    } label: {
                        Text(T("settings.appearance"))
                    }
                    .pickerStyle(.segmented)
                }

                Section(T("settings.language")) {
                    Picker(selection: languageBinding) {
                        ForEach(AppLanguage.allCases) { language in
                            Text(language.nativeName)
                                .environment(\.layoutDirection, language.isRightToLeft ? .rightToLeft : .leftToRight)
                                .tag(language)
                        }
                    } label: {
                        Text(T("settings.language"))
                    }
                }

                Section(T("settings.model")) {
                    HStack {
                        Text(T("settings.endpoint"))
                        Spacer()
                        Text("127.0.0.1:18943")
                            .monospaced()
                            .foregroundStyle(.secondary)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("settings.modelDir"))
                        Text(LocalModelRuntime.modelPath)
                            .monospaced()
                            .font(.caption)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                    }
                    Text(T("settings.modelHint"))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Section(T("settings.data")) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("settings.path"))
                        Text(dataPath)
                            .monospaced()
                            .font(.caption)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                    }
                    Button(T("settings.open")) {
                        NSWorkspace.shared.open(URL(fileURLWithPath: dataPath))
                    }
                    Text(T("settings.dataHint"))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Section {
                    Button(T("settings.terms")) {
                        showingTerms = true
                    }
                }
            }
            .navigationTitle(T("settings.title"))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }
                }
            }
            .sheet(isPresented: $showingTerms) {
                TermsReviewView()
            }
        }
    }
}

// MARK: - 外观模式

/// 跟随系统 / 浅色 / 深色
enum AppAppearance: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: String { rawValue }

    /// nil 表示跟随系统
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var titleKey: String {
        switch self {
        case .system: return "appearance.system"
        case .light: return "appearance.light"
        case .dark: return "appearance.dark"
        }
    }
}

/// 外观设置，改动立即持久化
final class AppearanceStore: ObservableObject {
    static let shared = AppearanceStore()

    private static let key = "app.appearance"

    @Published var current: AppAppearance {
        didSet {
            UserDefaults.standard.set(current.rawValue, forKey: Self.key)
            Self.syncWindowAppearance()
        }
    }

    private init() {
        let raw = UserDefaults.standard.string(forKey: Self.key) ?? ""
        // 以前的版本是强制深色，默认值沿用深色，老用户观感不变
        current = AppAppearance(rawValue: raw) ?? .dark
    }

    /// SwiftUI 的 preferredColorScheme 管不到已经存在的窗口标题栏，
    /// 这里同步一下 NSApp 的外观，让工具栏和系统控件跟着变。
    static func syncWindowAppearance() {
        let mode = AppearanceStore.shared.current
        switch mode {
        case .system:
            NSApp.appearance = nil
        case .light:
            NSApp.appearance = NSAppearance(named: .aqua)
        case .dark:
            NSApp.appearance = NSAppearance(named: .darkAqua)
        }
    }
}

extension Color {
    /// 跟随当前外观的窗口背景：深色下接近黑，浅色下接近白
    static var appWindowBackground: Color {
        #if os(macOS)
        return Color(nsColor: .windowBackgroundColor)
        #else
        return Color(.systemBackground)
        #endif
    }
}
