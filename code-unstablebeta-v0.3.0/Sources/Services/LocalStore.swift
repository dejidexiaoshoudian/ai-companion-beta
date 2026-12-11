import Foundation

/// 本地版存储：角色、聊天记录、长期记忆全部落在本机磁盘上，没有账号、没有网络请求。
///
/// 位置：~/Library/Application Support/AICompanionLite/
///   ├── agents.json              所有角色
///   ├── messages/<agentID>.json  该角色的聊天记录
///   └── memory/<agentID>.json    该角色的长期记忆 + 快照
///
/// 对外接口跟原来的 GiteeService 保持一致（同样的函数名、同样的 [String: Any] 字典），
/// 这样 View 层只需要把 `GiteeService.shared` 换成 `LocalStore.shared`，其余逻辑不动。
actor LocalStore {
    static let shared = LocalStore()

    /// 没有登录系统了，固定一个本地用户标识，供数据里保留 user_id 字段
    static let userID = "local"

    private let root: URL

    init() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support")
        root = base.appendingPathComponent("AICompanionLite", isDirectory: true)
    }

    // MARK: - 文件读写

    private func fileURL(_ relative: String) -> URL {
        root.appendingPathComponent(relative)
    }

    private func read<T: Decodable>(_ type: T.Type, _ relative: String) throws -> T? {
        let url = fileURL(relative)
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        let data = try Data(contentsOf: url)
        guard !data.isEmpty else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(type, from: data)
    }

    private func write<T: Encodable>(_ value: T, _ relative: String) throws {
        let url = fileURL(relative)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(value)
        try data.write(to: url, options: .atomic)
    }

    private func removeFile(_ relative: String) {
        let url = fileURL(relative)
        try? FileManager.default.removeItem(at: url)
    }

    private func agentsPath() -> String { "agents.json" }
    private func messagesPath(for agentID: String) -> String { "messages/\(agentID).json" }
    private func memoryPath(for agentID: String) -> String { "memory/\(agentID).json" }

    // MARK: - 角色

    func getAgents(userID: String) async throws -> [[String: Any]] {
        let agents = (try read([StoredAgent].self, agentsPath())) ?? []
        return agents
            .sorted { ($0.sortOrder, $0.createdAt) < ($1.sortOrder, $1.createdAt) }
            .map { $0.toDictionary() }
    }

    @discardableResult
    func createAgent(userID: String, name: String, systemPrompt: String, avatarData: String?,
                     temperature: Double, immersiveMode: Bool, sortOrder: Int) async throws -> [String: Any] {
        var agents = (try read([StoredAgent].self, agentsPath())) ?? []
        let agent = StoredAgent(
            id: UUID().uuidString,
            userID: userID,
            name: name,
            systemPrompt: systemPrompt,
            avatarData: avatarData,
            temperature: temperature,
            immersiveMode: immersiveMode,
            sortOrder: sortOrder,
            createdAt: Date(),
            updatedAt: Date()
        )
        agents.append(agent)
        try write(agents, agentsPath())
        return agent.toDictionary()
    }

    func updateAgent(agentID: String, name: String, systemPrompt: String, avatarData: String?,
                     temperature: Double, immersiveMode: Bool) async throws {
        var agents = (try read([StoredAgent].self, agentsPath())) ?? []
        guard let index = agents.firstIndex(where: { $0.id == agentID }) else {
            throw LocalStoreError.agentNotFound
        }
        agents[index].name = name
        agents[index].systemPrompt = systemPrompt
        agents[index].avatarData = avatarData
        agents[index].temperature = temperature
        agents[index].immersiveMode = immersiveMode
        agents[index].updatedAt = Date()
        try write(agents, agentsPath())
    }

    /// 删除角色：角色本体 + 它的聊天记录 + 它的长期记忆一起删掉
    func deleteAgent(agentID: String) async throws {
        var agents = (try read([StoredAgent].self, agentsPath())) ?? []
        agents.removeAll { $0.id == agentID }
        try write(agents, agentsPath())
        removeFile(messagesPath(for: agentID))
        removeFile(memoryPath(for: agentID))
    }

    // MARK: - 聊天记录

    func getMessages(agentID: String) async throws -> [[String: Any]] {
        let messages = (try read([StoredMessage].self, messagesPath(for: agentID))) ?? []
        return messages.map { $0.toDictionary() }
    }

    @discardableResult
    func addMessage(agentID: String, userID: String, role: String, content: String) async throws -> [String: Any] {
        var messages = (try read([StoredMessage].self, messagesPath(for: agentID))) ?? []
        let message = StoredMessage(
            id: UUID().uuidString,
            agentID: agentID,
            userID: userID,
            role: role,
            content: content,
            createdAt: Date()
        )
        messages.append(message)
        try write(messages, messagesPath(for: agentID))
        return message.toDictionary()
    }

    func updateMessage(messageID: String, content: String) async throws {
        let agents = (try read([StoredAgent].self, agentsPath())) ?? []
        for agent in agents {
            let path = messagesPath(for: agent.id)
            guard var messages = try read([StoredMessage].self, path) else { continue }
            if let index = messages.firstIndex(where: { $0.id == messageID }) {
                messages[index].content = content
                try write(messages, path)
                return
            }
        }
    }

    func deleteMessages(agentID: String) async throws {
        removeFile(messagesPath(for: agentID))
    }

    /// 回溯到指定消息：保留到这条（含），删掉后面所有
    func rollbackToMessage(agentID: String, messageID: String) async throws {
        let path = messagesPath(for: agentID)
        var messages = (try read([StoredMessage].self, path)) ?? []
        guard let index = messages.firstIndex(where: { $0.id == messageID }) else {
            throw LocalStoreError.messageNotFound
        }
        messages = Array(messages.prefix(through: index))
        try write(messages, path)
    }

    // MARK: - 长期记忆

    func getMemory(agentID: String) async throws -> AgentMemory? {
        guard let mem = try read(StoredMemory.self, memoryPath(for: agentID)) else { return nil }
        let snaps = (mem.history ?? []).map {
            MemorySnapshot(summary: $0.summary,
                           processedUserCount: $0.processedUserCount,
                           boundaryMessageId: $0.boundaryMessageId,
                           updatedAt: $0.updatedAt)
        }
        return AgentMemory(summary: mem.summary,
                           processedUserCount: mem.processedUserCount,
                           updatedAt: mem.updatedAt,
                           history: snaps)
    }

    func saveMemory(agentID: String, userID: String, summary: String, processedUserCount: Int,
                    history: [MemorySnapshot]? = nil) async throws {
        let existing = try read(StoredMemory.self, memoryPath(for: agentID))
        let snaps: [StoredSnapshot]?
        if let history = history {
            snaps = history.map {
                StoredSnapshot(summary: $0.summary,
                               processedUserCount: $0.processedUserCount,
                               boundaryMessageId: $0.boundaryMessageId,
                               updatedAt: $0.updatedAt)
            }
        } else {
            snaps = existing?.history
        }
        let memory = StoredMemory(agentID: agentID,
                                  userID: userID,
                                  summary: summary,
                                  processedUserCount: processedUserCount,
                                  updatedAt: Date(),
                                  history: snaps)
        try write(memory, memoryPath(for: agentID))
    }

    /// 记忆回退：回到目标用户发言条数之前的快照，聊天记录不动
    func rollbackMemory(agentID: String, targetUserCount: Int) async throws {
        guard let memory = try read(StoredMemory.self, memoryPath(for: agentID)) else { return }
        let snaps = memory.history ?? []
        var chosen: StoredSnapshot?
        // 严格小于：回退到第 k 条用户发言时，不能选到已经把这轮整合进去的快照
        for snap in snaps where snap.processedUserCount < targetUserCount { chosen = snap }
        let updated = StoredMemory(agentID: memory.agentID,
                                   userID: memory.userID,
                                   summary: chosen?.summary ?? "",
                                   processedUserCount: chosen?.processedUserCount ?? 0,
                                   updatedAt: Date(),
                                   history: snaps)
        try write(updated, memoryPath(for: agentID))
    }

    func clearMemory(agentID: String) async throws {
        removeFile(memoryPath(for: agentID))
    }
}

// MARK: - 磁盘结构（与原来云端 JSON 字段保持一致）

private struct StoredAgent: Codable {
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

    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "user_id": userID,
            "name": name,
            "system_prompt": systemPrompt,
            "temperature": temperature,
            "immersive_mode": immersiveMode,
            "sort_order": sortOrder,
            "created_at": ISO8601DateFormatter().string(from: createdAt),
            "updated_at": ISO8601DateFormatter().string(from: updatedAt)
        ]
        if let avatarData = avatarData {
            dict["avatar_data"] = avatarData
        }
        return dict
    }
}

private struct StoredMessage: Codable {
    let id: String
    let agentID: String
    let userID: String
    var role: String
    var content: String
    var createdAt: Date

    func toDictionary() -> [String: Any] {
        [
            "id": id,
            "agent_id": agentID,
            "user_id": userID,
            "role": role,
            "content": content,
            "created_at": ISO8601DateFormatter().string(from: createdAt)
        ]
    }
}

private struct StoredSnapshot: Codable {
    var summary: String
    var processedUserCount: Int
    var boundaryMessageId: String
    var updatedAt: Date
}

private struct StoredMemory: Codable {
    let agentID: String
    let userID: String
    var summary: String
    var processedUserCount: Int
    var updatedAt: Date
    var history: [StoredSnapshot]?
}

enum LocalStoreError: Error, LocalizedError {
    case agentNotFound
    case messageNotFound

    var errorDescription: String? {
        switch self {
        case .agentNotFound: return "角色不存在"
        case .messageNotFound: return "消息不存在"
        }
    }
}
