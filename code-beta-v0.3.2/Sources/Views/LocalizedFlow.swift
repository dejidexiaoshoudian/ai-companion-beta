import SwiftUI
import AppKit

// MARK: - 首次启动：选语言

/// 15 种语言用各自的本名列出，点一下就当场预览，按「继续」才作数。
struct LanguagePickerView: View {
    @ObservedObject private var store = LanguageStore.shared

    var body: some View {
        ZStack {
            Color.appWindowBackground.ignoresSafeArea()

            VStack(spacing: 26) {
                VStack(spacing: 10) {
                    Text(T("lang.title"))
                        .font(.system(size: 30, weight: .bold))
                    Text(T("lang.subtitle"))
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                ScrollView {
                    LazyVGrid(
                        columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                        spacing: 12
                    ) {
                        ForEach(AppLanguage.allCases) { language in
                            languageButton(language)
                        }
                    }
                    .padding(4)
                }
                .frame(maxWidth: 660, maxHeight: 430)

                Button {
                    store.commit()
                } label: {
                    Text(T("lang.continue"))
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 240, height: 44)
                        .background(
                            store.pending == nil ? Color.primary.opacity(0.12) : Color.accentColor,
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                }
                .buttonStyle(.plain)
                .disabled(store.pending == nil)
                .keyboardShortcut(.defaultAction)
            }
            .padding(40)
        }
    }

    private func languageButton(_ language: AppLanguage) -> some View {
        let selected = store.pending == language
        return Button {
            store.preview(language)
        } label: {
            HStack(spacing: 10) {
                Text(language.nativeName)
                    .font(.system(size: 17, weight: selected ? .semibold : .regular))
                    .environment(\.layoutDirection, language.isRightToLeft ? .rightToLeft : .leftToRight)
                Spacer(minLength: 6)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(selected ? Color.accentColor : Color.primary.opacity(0.25))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            .background(
                selected ? Color.accentColor.opacity(0.22) : Color.primary.opacity(0.06),
                in: RoundedRectangle(cornerRadius: 12)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(selected ? Color.accentColor.opacity(0.7) : Color.primary.opacity(0.08), lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 条款正文（语言页和设置页共用）

/// 正文段落：占位文字来自 TermsDocument，正式条款换掉那边就行。
struct TermsParagraphs: View {
    let language: AppLanguage

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(Array(TermsDocument.paragraphs(language).enumerated()), id: \.offset) { index, text in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(index + 1).")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text(text)
                        .font(.system(size: 15))
                        .lineSpacing(5)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
}

// MARK: - 首启门禁：必须滑到底才能同意

struct TermsGateView: View {
    @ObservedObject private var store = LanguageStore.shared
    @ObservedObject private var terms = TermsStore.shared

    @State private var declined = false
    @State private var reachedBottom = false

    var body: some View {
        ZStack {
            Color.appWindowBackground.ignoresSafeArea()
            if declined {
                declinedView
            } else {
                gateView
            }
        }
    }

    private var gateView: some View {
        VStack(spacing: 0) {
            VStack(spacing: 10) {
                Text(T("terms.title"))
                    .font(.system(size: 28, weight: .bold))

                Text(TermsDocument.notice(store.current))
                    .font(.system(size: 12))
                    .foregroundStyle(Color.orange.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
            }
            .padding(.top, 34)
            .padding(.bottom, 18)
            .padding(.horizontal, 40)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    TermsParagraphs(language: store.current)
                }
                .padding(.horizontal, 44)
                .padding(.vertical, 8)
                .frame(maxWidth: 720, alignment: .leading)
            }
            // 滚到底（或内容本来就不满一屏）才算读完
            .onScrollGeometryChange(for: Bool.self) { geo in
                isAtEnd(geo)
            } action: { _, atEnd in
                if atEnd {
                    reachedBottom = true
                }
            }

            VStack(spacing: 10) {
                if !reachedBottom {
                    Text(T("terms.hint"))
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 16) {
                    Button(T("terms.decline")) {
                        declined = true
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)

                    Button {
                        terms.accept()
                    } label: {
                        Text(T("terms.accept"))
                            .font(.system(size: 15, weight: .semibold))
                            .frame(minWidth: 210, minHeight: 42)
                            .background(
                                reachedBottom ? Color.accentColor : Color.primary.opacity(0.12),
                                in: RoundedRectangle(cornerRadius: 11)
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(!reachedBottom)
                    .keyboardShortcut(.defaultAction)
                }
            }
            .padding(.top, 14)
            .padding(.bottom, 26)
        }
    }

    private var declinedView: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.shield")
                .font(.system(size: 42))
                .foregroundStyle(.orange)
            Text(T("terms.declinedTitle"))
                .font(.system(size: 22, weight: .semibold))
                .multilineTextAlignment(.center)
            Text(T("terms.declinedBody"))
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            HStack(spacing: 14) {
                Button {
                    declined = false
                } label: {
                    Text(T("terms.readAgain"))
                        .font(.system(size: 14, weight: .medium))
                        .padding(.horizontal, 20)
                        .frame(height: 40)
                        .background(Color.primary.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)

                Button {
                    NSApp.terminate(nil)
                } label: {
                    Text(T("terms.quit"))
                        .font(.system(size: 14, weight: .medium))
                        .padding(.horizontal, 20)
                        .frame(height: 40)
                        .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 6)
        }
        .padding(40)
        .frame(maxWidth: 520)
    }

    /// 内容不满一屏，或者已经滚到最底部
    private func isAtEnd(_ geo: ScrollGeometry) -> Bool {
        let overflow = geo.contentSize.height - geo.containerSize.height
        if overflow <= 4 { return true }
        return geo.contentOffset.y >= overflow - 4
    }
}

// MARK: - 设置页里重新查看条款

struct TermsReviewView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var store = LanguageStore.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(TermsDocument.notice(store.current))
                        .font(.system(size: 12))
                        .foregroundStyle(Color.orange.opacity(0.9))

                    TermsParagraphs(language: store.current)
                }
                .padding(28)
                .frame(maxWidth: 760, alignment: .leading)
            }
            .navigationTitle(T("terms.title"))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }
                }
            }
        }
        .frame(minWidth: 620, minHeight: 520)
    }
}
