import SwiftUI
import AppKit

/// 本地版设置：本机模型、数据位置、语言、使用条款。
/// 没有账号、没有云端配置、没有退出登录。
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var langStore = LanguageStore.shared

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

    var body: some View {
        NavigationStack {
            Form {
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
                    HStack(alignment: .top) {
                        Text(T("settings.modelDir"))
                        Spacer()
                        Text(LocalModelRuntime.modelPath)
                            .monospaced()
                            .font(.caption)
                            .multilineTextAlignment(.trailing)
                            .textSelection(.enabled)
                    }
                    Text(T("settings.modelHint"))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Section(T("settings.data")) {
                    HStack(alignment: .top) {
                        Text(T("settings.path"))
                        Spacer()
                        Text(dataPath)
                            .monospaced()
                            .font(.caption)
                            .multilineTextAlignment(.trailing)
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
