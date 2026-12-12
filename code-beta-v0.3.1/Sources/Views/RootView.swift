import SwiftUI

#if os(macOS)
import AppKit

/// 全屏时从「初始设置」切到主界面：窗口已经存在，但 NSToolbar 不会重新注册后来才出现的按钮，
/// 表现就是顶部工具栏一片空白，退出全屏再进才恢复。
/// 这里在阶段切换后主动让工具栏重新校验、重排一次。
private func refreshWindowToolbarAfterStageChange() {
    let apply: () -> Void = {
        guard let window = NSApp.mainWindow ?? NSApp.windows.first(where: { $0.isVisible }) else { return }
        guard let toolbar = window.toolbar else { return }

        if window.styleMask.contains(.fullScreen) {
            // 全屏下先撤再挂，逼 NSToolbar 重建可见项
            toolbar.isVisible = false
            DispatchQueue.main.async {
                toolbar.isVisible = true
                toolbar.validateVisibleItems()
                window.contentView?.needsLayout = true
                window.contentView?.layoutSubtreeIfNeeded()
            }
        } else {
            toolbar.validateVisibleItems()
            window.contentView?.needsLayout = true
            window.contentView?.layoutSubtreeIfNeeded()
        }
    }
    // 立即试一次，等这次布局结束再补一次，避开全屏动画的时序问题
    DispatchQueue.main.async(execute: apply)
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: apply)
}
#endif

/// 根视图：四段式门禁
/// 1) 第一次进应用先选语言 → 2) 看完并同意使用条款 → 3) 解压本地模型与 LLM 运行环境 → 4) 才进角色列表
struct RootView: View {
    @ObservedObject private var lang = LanguageStore.shared
    @ObservedObject private var terms = TermsStore.shared
    @ObservedObject private var installer = ModelInstaller.shared
    @ObservedObject private var appearance = AppearanceStore.shared

    private enum Stage: String {
        case language, terms, setup, app
    }

    private var stage: Stage {
        if !lang.hasChosen { return .language }
        if !terms.hasAcceptedCurrent { return .terms }
        if !installer.gatePassed { return .setup }
        return .app
    }

    var body: some View {
        Group {
            switch stage {
            case .language:
                LanguagePickerView()
            case .terms:
                TermsGateView()
            case .setup:
                SetupView()
            case .app:
                AgentListView()
            }
        }
        // 换语言时把整棵视图重建一遍，所有 T() 文案随之更新
        // 注意：不要在整棵视图上挂 layoutDirection = .rightToLeft，macOS 上会让窗口内容整块空白；
        // 阿拉伯语只在语言列表这类单项上单独切方向（见 LanguagePickerView）
        .id(stage.rawValue + "|" + lang.current.rawValue)
        // 外观由设置决定：跟随系统 / 浅色 / 深色（默认深色）
        .preferredColorScheme(appearance.current.colorScheme)
        #if os(macOS)
        // 门禁走完、切进主界面时，把窗口工具栏重新挂一遍，修全屏下按钮空白
        .onChange(of: stage) { _, newStage in
            if newStage == .app { refreshWindowToolbarAfterStageChange() }
        }
        .onAppear {
            if stage == .app { refreshWindowToolbarAfterStageChange() }
        }
        #endif
    }
}
