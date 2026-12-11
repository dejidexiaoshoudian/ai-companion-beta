import Foundation
import SwiftData
import SwiftUI

// MARK: - 用户账号
@Model
final class UserAccount {
    var id: UUID = UUID()
    var userID: String = ""          // 系统生成的用户ID
    var passwordHash: String = ""    // 密码哈希（简单处理，实际应加salt）
    var createdAt: Date = Date()
    var isCurrentUser: Bool = false  // 是否为当前登录用户

    init(userID: String, passwordHash: String) {
        self.userID = userID
        self.passwordHash = passwordHash
        self.isCurrentUser = true
    }
}

// MARK: - 全局设置（同账号共享）
@Model
final class GlobalSettings {
    var id: UUID = UUID()
    var apiKey: String = ""
    var baseURL: String = "https://api.deepseek.com"
    var modelName: String = "deepseek-chat"
    var temperature: Double = 0.8
    var maxTokens: Int = 4096
    var topP: Double = 1.0
    var frequencyPenalty: Double = 0
    var presencePenalty: Double = 0
    var streamOutput: Bool = true
    var userID: String = ""  // 关联的用户ID

    init(userID: String) {
        self.userID = userID
    }
}

// MARK: - 智能体（只存角色相关，API配置用全局的）
@Model
final class AgentModel {
    var id: UUID = UUID()
    var name: String = ""
    var avatarData: Data?
    var systemPrompt: String = ""
    var temperature: Double = 0.8      // 可覆盖全局温度，-1表示用全局
    var immersiveMode: Bool = false
    var createdAt: Date = Date()
    var sortOrder: Int = 0
    var userID: String = ""  // 所属用户

    @Relationship(deleteRule: .cascade, inverse: \ChatMessage.agent)
    var messages: [ChatMessage]?

    init(
        name: String = "新智能体",
        systemPrompt: String = "",
        temperature: Double = 0.8,
        immersiveMode: Bool = false,
        sortOrder: Int = 0,
        userID: String = ""
    ) {
        self.name = name
        self.systemPrompt = systemPrompt
        self.temperature = temperature
        self.immersiveMode = immersiveMode
        self.sortOrder = sortOrder
        self.userID = userID
        self.messages = []
    }

    var avatarImage: Image? {
        guard let data = avatarData, let platformImage = PlatformImage(data: data) else { return nil }
        #if os(iOS)
        return Image(uiImage: platformImage)
        #else
        return Image(nsImage: platformImage)
        #endif
    }
}

#if os(iOS)
import UIKit
typealias PlatformImage = UIImage
#else
import AppKit
typealias PlatformImage = NSImage
#endif

// MARK: - 聊天消息
@Model
final class ChatMessage: Identifiable {
    var id: UUID = UUID()
    var content: String = ""
    var role: String = ""
    var timestamp: Date = Date()
    var agent: AgentModel?

    init(content: String, role: MessageRole, agent: AgentModel? = nil) {
        self.content = content
        self.role = role.rawValue
        self.agent = agent
    }

    var messageRole: MessageRole {
        MessageRole(rawValue: role) ?? .user
    }
}

enum MessageRole: String, Codable {
    case system
    case user
    case assistant
}

// MARK: - 密码工具
enum PasswordUtil {
    static func hash(_ password: String) -> String {
        // 简单哈希，实际应用应加salt用SHA256
        var hash = 0
        for char in password.unicodeScalars {
            hash = (hash * 31 + Int(char.value)) % 1000000007
        }
        return "\(hash)"
    }

    static func verify(_ password: String, hash: String) -> Bool {
        return Self.hash(password) == hash
    }

    static func generateUserID() -> String {
        // 生成8位用户ID（大写字母+数字）
        let chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
        return String((0..<8).map { _ in chars.randomElement()! })
    }
}
