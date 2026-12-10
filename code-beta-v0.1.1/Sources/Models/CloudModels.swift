import Foundation
import SwiftUI

// 云端智能体模型
struct CloudAgent: Identifiable, Equatable, Hashable {
    let id: String
    let userID: String
    var name: String
    var systemPrompt: String
    var avatarData: String?
    var temperature: Double
    var immersiveMode: Bool
    var sortOrder: Int
    var createdAt: Date
    var updatedAt: Date

    init?(from dict: [String: Any]) {
        guard let id = dict["id"] as? String,
              let userID = dict["user_id"] as? String,
              let name = dict["name"] as? String else {
            return nil
        }
        self.id = id
        self.userID = userID
        self.name = name
        self.systemPrompt = dict["system_prompt"] as? String ?? ""
        self.avatarData = dict["avatar_data"] as? String
        self.temperature = dict["temperature"] as? Double ?? -1
        self.immersiveMode = dict["immersive_mode"] as? Bool ?? false
        self.sortOrder = dict["sort_order"] as? Int ?? 0

        let dateFormatter = ISO8601DateFormatter()
        if let createdStr = dict["created_at"] as? String {
            self.createdAt = dateFormatter.date(from: createdStr) ?? Date()
        } else {
            self.createdAt = Date()
        }
        if let updatedStr = dict["updated_at"] as? String {
            self.updatedAt = dateFormatter.date(from: updatedStr) ?? Date()
        } else {
            self.updatedAt = Date()
        }
    }

    var avatarImage: Image? {
        guard let avatarData = avatarData,
              let data = Data(base64Encoded: avatarData),
              let platformImage = PlatformImage(data: data) else {
            return nil
        }
        #if os(iOS)
        return Image(uiImage: platformImage)
        #else
        return Image(nsImage: platformImage)
        #endif
    }
}

// 云端聊天消息模型
struct CloudMessage: Identifiable, Equatable {
    let id: String
    let agentID: String
    let userID: String
    var role: String
    var content: String
    var createdAt: Date

    init?(from dict: [String: Any]) {
        guard let id = dict["id"] as? String,
              let agentID = dict["agent_id"] as? String,
              let userID = dict["user_id"] as? String,
              let role = dict["role"] as? String,
              let content = dict["content"] as? String else {
            return nil
        }
        self.id = id
        self.agentID = agentID
        self.userID = userID
        self.role = role
        self.content = content

        let dateFormatter = ISO8601DateFormatter()
        if let createdStr = dict["created_at"] as? String {
            self.createdAt = dateFormatter.date(from: createdStr) ?? Date()
        } else {
            self.createdAt = Date()
        }
    }

    var messageRole: MessageRole {
        role == "user" ? .user : .assistant
    }
}

// 记忆快照（整合前保存的旧记忆状态，供记忆回退）
struct MemorySnapshot: Equatable {
    var summary: String
    var processedUserCount: Int
    var boundaryMessageId: String
    var updatedAt: Date
}

// 角色长期记忆（每角色一份，存本机 memory/{agentID}.json）
struct AgentMemory: Equatable {
    var summary: String
    var processedUserCount: Int   // 已被整合进记忆的用户发言条数（按5轮触发）
    var updatedAt: Date
    var history: [MemorySnapshot]  // 整合前的旧状态快照，用于回退
}

// 云端全局设置模型
struct CloudSettings {    let apiKey: String
    let baseURL: String
    let modelName: String
    let temperature: Double
    let maxTokens: Int
    let topP: Double
    let frequencyPenalty: Double
    let presencePenalty: Double
    let streamOutput: Bool

    init?(from dict: [String: Any]) {
        self.apiKey = dict["api_key"] as? String ?? ""
        self.baseURL = dict["base_url"] as? String ?? "https://api.deepseek.com"
        self.modelName = dict["model_name"] as? String ?? "deepseek-chat"
        self.temperature = dict["temperature"] as? Double ?? 0.8
        self.maxTokens = dict["max_tokens"] as? Int ?? 2048
        self.topP = dict["top_p"] as? Double ?? 1.0
        self.frequencyPenalty = dict["frequency_penalty"] as? Double ?? 0.0
        self.presencePenalty = dict["presence_penalty"] as? Double ?? 0.0
        self.streamOutput = dict["stream_output"] as? Bool ?? true
    }
}
