#if os(iOS)
import SwiftUI
import SwiftData
import UIKit

// MARK: - 截图支持（仅用于UI验证，不影响正式功能）
enum ScreenshotSupport {
    /// 生成一张紫蓝渐变星星头像
    static func makeAvatarData() -> Data {
        let size = CGSize(width: 600, height: 600)
        let renderer = UIGraphicsImageRenderer(size: size)
        let img = renderer.image { ctx in
            let colors = [UIColor.systemPurple.cgColor, UIColor.systemBlue.cgColor]
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                      colors: colors as CFArray, locations: [0, 1])!
            ctx.cgContext.drawLinearGradient(gradient,
                                             start: .zero,
                                             end: CGPoint(x: size.width, y: size.height),
                                             options: [])
            let star = "★" as NSString
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 260, weight: .bold),
                .foregroundColor: UIColor.white
            ]
            let sz = star.size(withAttributes: attrs)
            star.draw(at: CGPoint(x: (size.width - sz.width) / 2,
                                  y: (size.height - sz.height) / 2),
                      withAttributes: attrs)
        }
        return img.pngData() ?? Data()
    }
}

@MainActor
final class ScreenshotStore: ObservableObject {
    @Published var container: ModelContainer?
    @Published var agent: AgentModel?

    func prepare(mode: String) {
        guard container == nil else { return }
        do {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let c = try ModelContainer(for: AgentModel.self, ChatMessage.self,
                                       configurations: config)
            let needsAgent = mode != "edit"
            if needsAgent {
                let agent = makeAgent(mode: mode)
                let convo: [(String, MessageRole)] = [
                    ("你好呀！", .user),
                    ("你好！很高兴见到你，今天过得怎么样？", .assistant),
                    ("我刚写完作业，超级开心！", .user),
                    ("太棒了！要不要聊聊你今天在学校遇到的有趣的事？", .assistant)
                ]
                for (text, role) in convo {
                    c.mainContext.insert(ChatMessage(content: text, role: role, agent: agent))
                }
                c.mainContext.insert(agent)
                try? c.mainContext.save()
                self.agent = agent
            }
            self.container = c
        } catch {
            print("截图容器创建失败: \(error)")
        }
    }

    private func makeAgent(mode: String) -> AgentModel {
        let agent = AgentModel(
            name: "小星",
            systemPrompt: "你是一个温柔、开朗的好朋友，名叫小星，说话亲切可爱。",
            apiKey: "sk-demo",
            modelName: "gpt-4o",
            temperature: 0.8,
            immersiveMode: mode == "immersive"
        )
        agent.avatarData = ScreenshotSupport.makeAvatarData()
        return agent
    }
}

struct ScreenshotRootView: View {
    let mode: String
    @StateObject private var store = ScreenshotStore()

    var body: some View {
        Group {
            if let container = store.container {
                if mode == "edit" {
                    NavigationStack { AgentEditView(agent: nil) }
                        .modelContainer(container)
                } else if let agent = store.agent {
                    NavigationStack { ChatView(agent: agent) }
                        .modelContainer(container)
                } else {
                    ProgressView()
                }
            } else {
                ProgressView()
            }
        }
        .onAppear { store.prepare(mode: mode) }
    }
}
#endif
