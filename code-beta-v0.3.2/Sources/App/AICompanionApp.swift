import SwiftUI
import SwiftData

/// 本地版入口：只做「本地大模型对话」+「隐藏智能体」。
/// 语音、特殊智能体、增强/感官智能体、群聊、iPhone 网关都已剥离。
@main
struct AICompanionApp: App {
    init() {
        // 本地 Qwen 服务随 App 启动：先把 127.0.0.1:18943 挂起来，模型在后台加载
        LocalModelRuntime.shared.bootstrap()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [AgentModel.self, ChatMessage.self, UserAccount.self, GlobalSettings.self], isAutosaveEnabled: true)
        .defaultSize(width: 1000, height: 700)
    }
}
