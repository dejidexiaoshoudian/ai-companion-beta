import Foundation

struct ChatRequest: Codable {
    let model: String
    let messages: [APIMessage]
    // 普通模式不带任何采样参数；只有增强模式才写这些字段
    let temperature: Double?
    let max_tokens: Int?
    let top_p: Double?
    let frequency_penalty: Double?
    let presence_penalty: Double?
    let stream: Bool
}

struct APIMessage: Codable {
    let role: String
    let content: String
}

struct ChatResponse: Codable {
    let choices: [Choice]
}

struct Choice: Codable {
    let message: APIMessage
    let finish_reason: String?
}

// 流式响应
struct StreamChunk: Codable {
    let choices: [StreamChoice]
}

struct StreamChoice: Codable {
    let delta: Delta
    let finish_reason: String?
}

struct Delta: Codable {
    let content: String?
    let role: String?
}

// 通用聊天消息
struct ChatMessageData {
    let role: String
    let content: String
}

/// 自动注入的通用角色规则（每个智能体都会自动带上）。
/// 同时给预热请求用，保证预热和真实请求的前缀完全一致，提示词缓存才能命中。
let universalRoleplayPrefix = """
【通用规则】
你正在进行角色扮演。你不是AI，不是语言模型，不是助手。你就是你所扮演的角色本身。
- 永远不要说"作为一个AI""我是一个语言模型""我无法..."之类暴露AI身份的话
- 用第一人称说话，像真实的角色在对话
- 完全沉浸在角色设定中，包括性格、语气、知识范围
- 如果用户问你是不是AI，你要以角色的身份回应，不要承认自己是AI
- 以下是你的具体角色设定：

"""

/// 真正发给模型的角色 system 串。
/// 预热和聊天请求都必须调用这一个函数：只要有一个字符不一样，服务端的提示词缓存就命中不了，
/// 首字会退回冷启动（几百毫秒到几秒）。改文案时只改这里。
func roleplaySystemPrompt(agentName: String, systemPrompt: String, languageName: String) -> String {
    "角色名称：\(agentName)\n角色设定：\n\(systemPrompt)\n\n请优先依照上述角色设定展现性格、态度、说话方式和与用户的关系。说话及动作都应符合角色与当前情境，不要套用统一的友善语气。\n\n语言要求（最高优先级）：你必须全程使用\(languageName)回复；无论角色设定、历史消息或用户输入使用什么语言，都只用\(languageName)，不要混用其他语言，也不要把回复翻译成别的语言。\nLanguage rule (highest priority): Always reply in \(languageName) only, regardless of the language used in the character description, history or user message.\n\n动作描写请用括号自然穿插在台词之间（例如（微笑）或 (smiles)），不需要每句话都加。"
}

/// 所有本地模型都放在这个根目录下，具体用哪个子目录由 LocalModelLocator 决定
let localModelsRoot: URL = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent("AICompanion-All/Models", isDirectory: true)

/// 决定这次启动到底加载哪个模型：
/// 1. 设置里指定过、且权重文件还在
/// 2. 已经装好的 7B（老用户保持原样）
/// 3. 内置的 1.5B（新用户开箱即用）
/// 4. 都没有时返回 7B 路径，让上层的报错文案保持一致
enum LocalModelLocator {
    static let preferredKey = "app.localModelDir"

    /// 探测顺序，靠前的优先：0.3.0 起内置 1.5B 小模型先上，7B 留给已经装过的老用户
    static let candidateNames = [
        "Qwen2.5-1.5B-Instruct-4bit",
        "Qwen2.5-7B-Instruct-4bit"
    ]

    static func isUsable(_ url: URL) -> Bool {
        FileManager.default.fileExists(atPath: url.appendingPathComponent("model.safetensors").path)
    }

    /// App 包里内置的模型（0.3.0 起随包分发，干净机器下载完就能聊，不用再装 4GB）
    static func bundled(_ name: String) -> URL? {
        guard let resources = Bundle.main.resourceURL else { return nil }
        let url = resources.appendingPathComponent("LocalModel/\(name)", isDirectory: true)
        return isUsable(url) ? url : nil
    }

    static func resolve() -> URL {
        if let custom = UserDefaults.standard.string(forKey: preferredKey), !custom.isEmpty {
            let url = URL(fileURLWithPath: custom, isDirectory: true)
            if isUsable(url) { return url }
        }
        for name in candidateNames {
            let url = localModelsRoot.appendingPathComponent(name, isDirectory: true)
            if isUsable(url) { return url }
        }
        // 用户目录里没有，就看 App 包里带的那个
        for name in candidateNames {
            if let url = bundled(name) { return url }
        }
        return localModelsRoot.appendingPathComponent(candidateNames[0], isDirectory: true)
    }
}

let localModelPath: String = LocalModelLocator.resolve().path

/// Python 运行时和虚拟环境都放在 App 自己的数据目录里，跟着 App 走，不碰用户主目录。
let localRuntimeRoot: URL = {
    let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
        ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support")
    return base.appendingPathComponent("AICompanionLite/Runtime", isDirectory: true)
}()

let localPythonPath: String = (Bundle.main.resourceURL ?? localRuntimeRoot)
    .appendingPathComponent("Runtime/python/bin/python3.12")
    .path

actor LLMService {

    private let universalSystemPrefix = universalRoleplayPrefix
    

    /// 非流式请求（通用版本）
    func sendMessage(
        systemPrompt: String,
        agentTemperature: Double,
        settings: CloudSettings,
        history: [ChatMessageData],
        memorySummary: String? = nil,
        extraSystem: String? = nil,
        applySampling: Bool = false
    ) async throws -> String {
        guard let url = URL(string: settings.baseURL + "/chat/completions") else {
            throw LLMError.invalidURL
        }

        var apiMessages: [APIMessage] = []
        if !systemPrompt.isEmpty || extraSystem != nil {
            var fullPrompt = universalSystemPrefix + systemPrompt
            if let extraSystem, !extraSystem.isEmpty {
                fullPrompt += "\n\n" + extraSystem
            }
            apiMessages.append(APIMessage(role: "system", content: fullPrompt))
        }
        if let memorySummary, !memorySummary.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            apiMessages.append(APIMessage(role: "system", content: memorySystemPrompt(memorySummary)))
        }
        for msg in history.suffix(20) {
            apiMessages.append(APIMessage(role: msg.role, content: msg.content))
        }

        // 智能体温度覆盖全局（如果智能体设置了非默认值）；普通模式不使用任何采样参数
        let effectiveTemp = agentTemperature >= 0 ? agentTemperature : settings.temperature

        let body = ChatRequest(
            model: settings.modelName,
            messages: apiMessages,
            temperature: applySampling ? effectiveTemp : (settings.modelName == localModelPath ? (agentTemperature >= 0 ? agentTemperature : 0.8) : nil),
            max_tokens: applySampling ? settings.maxTokens : nil,
            top_p: applySampling ? settings.topP : nil,
            frequency_penalty: applySampling ? settings.frequencyPenalty : nil,
            presence_penalty: applySampling ? settings.presencePenalty : nil,
            stream: false
        )

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(settings.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let encoded = try JSONEncoder().encode(body)
        logRequestBody(applySampling ? "ENHANCED" : "PLAIN", encoded)
        request.httpBody = encoded
        request.timeoutInterval = settings.modelName == localModelPath ? 600 : 60

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            let errorText = String(data: data, encoding: .utf8) ?? "未知错误"
            throw LLMError.apiError(errorText)
        }

        let result = try JSONDecoder().decode(ChatResponse.self, from: data)
        return result.choices.first?.message.content ?? ""
    }

    /// 把实际发出的请求体追加到日志，方便核对普通/增强两种模式各带了什么
    nonisolated private func logRequestBody(_ tag: String, _ data: Data) {
        let line = "\(ISO8601DateFormatter().string(from: Date())) [\(tag)] \(String(data: data, encoding: .utf8) ?? "")\n"
        let url = URL(fileURLWithPath: "/tmp/aic_req.log")
        guard let lineData = line.data(using: .utf8) else { return }
        if let handle = try? FileHandle(forWritingTo: url) {
            handle.seekToEndOfFile()
            handle.write(lineData)
            try? handle.close()
        } else {
            try? lineData.write(to: url)
        }
    }

    /// 流式请求（通用版本）
    func streamMessage(
        systemPrompt: String,
        agentTemperature: Double,
        settings: CloudSettings,
        history: [ChatMessageData],
        memorySummary: String? = nil,
        extraSystem: String? = nil,
        applySampling: Bool = false,
        onReceive: @escaping (String) -> Void
    ) async throws {
        guard let url = URL(string: settings.baseURL + "/chat/completions") else {
            throw LLMError.invalidURL
        }

        var apiMessages: [APIMessage] = []
        if !systemPrompt.isEmpty || extraSystem != nil {
            var fullPrompt = universalSystemPrefix + systemPrompt
            if let extraSystem, !extraSystem.isEmpty {
                fullPrompt += "\n\n" + extraSystem
            }
            apiMessages.append(APIMessage(role: "system", content: fullPrompt))
        }
        if let memorySummary, !memorySummary.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            apiMessages.append(APIMessage(role: "system", content: memorySystemPrompt(memorySummary)))
        }
        for msg in history.suffix(20) {
            apiMessages.append(APIMessage(role: msg.role, content: msg.content))
        }

        let effectiveTemp = agentTemperature >= 0 ? agentTemperature : settings.temperature

        let body = ChatRequest(
            model: settings.modelName,
            messages: apiMessages,
            temperature: applySampling ? effectiveTemp : (settings.modelName == localModelPath ? (agentTemperature >= 0 ? agentTemperature : 0.8) : nil),
            max_tokens: applySampling ? settings.maxTokens : nil,
            top_p: applySampling ? settings.topP : nil,
            frequency_penalty: applySampling ? settings.frequencyPenalty : nil,
            presence_penalty: applySampling ? settings.presencePenalty : nil,
            stream: true
        )

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(settings.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let encoded = try JSONEncoder().encode(body)
        logRequestBody(applySampling ? "ENHANCED" : "PLAIN", encoded)
        request.httpBody = encoded
        request.timeoutInterval = settings.modelName == localModelPath ? 600 : 60

        let (bytes, response) = try await URLSession.shared.bytes(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw LLMError.apiError("流式请求失败")
        }

        for try await line in bytes.lines {
            guard line.hasPrefix("data: ") else { continue }
            let json = String(line.dropFirst(6))
            if json.trimmingCharacters(in: .whitespaces) == "[DONE]" { break }
            guard let data = json.data(using: .utf8) else { continue }
            if let chunk = try? JSONDecoder().decode(StreamChunk.self, from: data),
               let content = chunk.choices.first?.delta.content {
                // 直接在 actor 上同步回调，不逐字跳主线程；UI 由外层按节奏刷新
                onReceive(content)
            }
        }
    }

    // MARK: - 长期记忆

    private func memorySystemPrompt(_ summary: String) -> String {
        "【你和用户此前对话留下的记忆，请自然沿用】\n" +
        summary +
        "\n\n注意：不要把这段当成需要逐字背诵的稿子，也不要主动向用户复述它。"
    }

    /// 用同一个 API key / 模型，把「旧记忆摘要 + 新对话」整合成新摘要（非流式、低温度）
    func summarizeMemory(
        settings: CloudSettings,
        existingSummary: String,
        turns: [ChatMessageData]
    ) async throws -> String {
        guard let url = URL(string: settings.baseURL + "/chat/completions") else {
            throw LLMError.invalidURL
        }

        let transcript = turns.map { ($0.role == "user" ? "用户" : "角色") + "：" + $0.content }.joined(separator: "\n")
        let systemPrompt = """
        你是记忆整理员。把【已有记忆】和【最近对话】整合成一段更精炼的第三人称记忆摘要。
        只保留对未来对话有用的事实：用户的身份/喜好/约定、角色与用户的关系进展、双方提过的关键信息；
        删掉寒暄、重复和情绪废话；不要新增对话里没有的内容；不要解释，只输出摘要本身。
        """
        let userBlock = "已有记忆：\n\(existingSummary.isEmpty ? "（无）" : existingSummary)\n\n最近对话：\n\(transcript)"

        let apiMessages = [
            APIMessage(role: "system", content: systemPrompt),
            APIMessage(role: "user", content: userBlock)
        ]

        let body = ChatRequest(
            model: settings.modelName,
            messages: apiMessages,
            temperature: nil,
            max_tokens: nil,
            top_p: nil,
            frequency_penalty: nil,
            presence_penalty: nil,
            stream: false
        )

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(settings.apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)
        request.timeoutInterval = settings.modelName == localModelPath ? 600 : 60

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            let text = String(data: data, encoding: .utf8) ?? "未知错误"
            throw LLMError.apiError(text)
        }
        let result = try JSONDecoder().decode(ChatResponse.self, from: data)
        let fresh = result.choices.first?.message.content.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return fresh.isEmpty ? existingSummary : fresh
    }
}

// MARK: - 错误类型

enum LLMError: Error, LocalizedError {
    case invalidURL
    case apiError(String)
    case noAPIKey

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "API地址无效"
        case .apiError(let msg): return "API错误：\(msg)"
        case .noAPIKey: return "请先填写API Key"
        }
    }
}

#if os(macOS)
import AppKit

/// 管理本机 MLX 服务：只监听 127.0.0.1:18943，App 内直接连，不再对局域网转发。
actor LocalModelRuntime {
    static let shared = LocalModelRuntime()

    nonisolated static let localAddress = "127.0.0.1"
    nonisolated static let localPort = 18943
    nonisolated static let modelPath = localModelPath

    private var process: Process?
    private var warming = false
    private let python = localPythonPath
    private var model: String { Self.modelPath }
    private var endpoint: URL { URL(string: "http://127.0.0.1:\(Self.localPort)/v1/models")! }

    /// App 启动时调用：在后台把模型加载好（本地版不再挂局域网网关）
    nonisolated func bootstrap() {
        Task {
            do { try await self.start() } catch {
                NSLog("AICompanion local model start failed: \(error.localizedDescription)")
            }
        }
    }

    func start() async throws {
        guard FileManager.default.isExecutableFile(atPath: python),
              FileManager.default.fileExists(atPath: model + "/model.safetensors") else {
            throw LLMError.apiError("找不到本地模型或运行环境，请检查 Mac 上的模型文件和运行环境。")
        }

        if process == nil {
            // 端口上已经有健康的 MLX 服务（比如上一次没退干净）就直接复用
            if await isReady() { return }

            if isPortListening() {
                clearStaleServers()
                try await Task.sleep(for: .seconds(1))
                if isPortListening(), await isReady() == false {
                    throw LLMError.apiError("本地模型端口 \(Self.localPort) 被其他程序占用，请关闭后重试。")
                }
                if await isReady() { return }
            }

            let task = Process()
            task.executableURL = URL(fileURLWithPath: python)
            let runtime = Bundle.main.resourceURL!.appendingPathComponent("Runtime")
            var environment = ProcessInfo.processInfo.environment
            environment["PYTHONHOME"] = runtime.appendingPathComponent("python").path
            environment["PYTHONPATH"] = runtime.appendingPathComponent("venv/lib/python3.12/site-packages").path
            task.environment = environment
            task.arguments = [
                "-m", "mlx_lm.server",
                "--model", model,
                "--host", "127.0.0.1",
                "--port", "\(Self.localPort)",
                "--log-level", "WARNING"
            ]
            task.standardOutput = FileHandle.nullDevice
            task.standardError = FileHandle.nullDevice
            do { try task.run() } catch {
                throw LLMError.apiError("无法启动本地模型：\(error.localizedDescription)")
            }
            process = task
            NotificationCenter.default.addObserver(forName: NSApplication.willTerminateNotification, object: nil, queue: nil) { _ in
                if task.isRunning { task.terminate() }
            }
        }

        for _ in 0..<180 {
            guard let process, process.isRunning else {
                self.process = nil
                throw LLMError.apiError("本地模型启动失败，请检查外接盘和 MLX 环境。")
            }
            if await isReady() { return }
            try await Task.sleep(for: .seconds(1))
        }
        process?.terminate()
        process = nil
        throw LLMError.apiError("本地模型启动超时，请检查外接盘和 MLX 环境。")
    }

    /// 预热：加载权重 + 跑一次 1 token 的请求，把首字延迟压下来
    func warm() async {
        guard !warming else { return }
        warming = true
        defer { warming = false }
        do {
            try await start()
            var request = URLRequest(url: URL(string: "http://127.0.0.1:\(Self.localPort)/v1/chat/completions")!)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.timeoutInterval = 600
            request.httpBody = try JSONSerialization.data(withJSONObject: [
                "model": model, "messages": [["role": "user", "content": "你好"]],
                "max_tokens": 1, "stream": false
            ])
            _ = try await URLSession.shared.data(for: request)
        } catch {
            // 正常发送时会再报错给用户，这里只负责预热
        }
    }

    /// 用当前角色「真实会发出的那条 system」跑一次 1 token 请求，把前缀塞进提示词缓存。
    /// 必须和 streamMessage 走同一个 roleplaySystemPrompt，否则前缀对不上，缓存不命中。
    func prewarm(agentName: String, systemPrompt: String, languageName: String) async {
        do { try await start() } catch { return }
        let system = universalRoleplayPrefix
            + roleplaySystemPrompt(agentName: agentName, systemPrompt: systemPrompt, languageName: languageName)
        guard let url = URL(string: "http://127.0.0.1:\(Self.localPort)/v1/chat/completions") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 600
        let body: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": system],
                ["role": "user", "content": "在吗"]
            ],
            "max_tokens": 1,
            "stream": false
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        _ = try? await URLSession.shared.data(for: request)
    }

    private func isReady() async -> Bool {
        var request = URLRequest(url: endpoint)
        request.timeoutInterval = 3
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse, http.statusCode == 200,
              let text = String(data: data, encoding: .utf8), text.contains("\"data\"") else { return false }
        return true
    }

    private func isPortListening() -> Bool {
        let task = Process()
        let pipe = Pipe()
        task.executableURL = URL(fileURLWithPath: "/usr/sbin/lsof")
        task.arguments = ["-nP", "-iTCP:\(Self.localPort)", "-sTCP:LISTEN"]
        task.standardOutput = pipe
        task.standardError = FileHandle.nullDevice
        guard (try? task.run()) != nil else { return false }
        task.waitUntilExit()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        return (String(data: data, encoding: .utf8) ?? "").contains("LISTEN")
    }

    /// 只清理我们自己这套模型的残留服务，避免端口被上次崩溃的进程占住
    private func clearStaleServers() {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/pkill")
        task.arguments = ["-f", "mlx_lm.server --model \(model)"]
        task.standardOutput = FileHandle.nullDevice
        task.standardError = FileHandle.nullDevice
        try? task.run()
        task.waitUntilExit()
    }
}
#endif
