import SwiftUI

/// 本地版聊天页：只走本机 Qwen（127.0.0.1:18943），没有云端模型开关，也没有语音输入。
struct ChatView: View {
    let agent: CloudAgent
    let userID: String
    // 由父级（角色列表）提供：删除后返回列表、编辑后刷新列表
    var onAgentDeleted: (() -> Void)? = nil
    var onAgentUpdated: (() -> Void)? = nil

    // 编辑角色后用最新数据覆盖显示；id 不变
    @State private var agentOverride: CloudAgent?
    private var current: CloudAgent { agentOverride ?? agent }

    @State private var messages: [CloudMessage] = []
    @State private var displayedMessages: [CloudMessage] = [] // 回退后画面截断用，messages 保留全量
    @State private var inputText = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var streamingText = ""
    @State private var isStreaming = false
    @State private var streamingMessageId: String?
    @State private var isLoadingMessages = true
    @State private var showClearConfirm = false
    @State private var showEditAgent = false
    @State private var showDeleteConfirm = false

    // 长期记忆
    @State private var memorySummary = ""
    @State private var processedUserCount = 0
    @State private var memoryHistory: [MemorySnapshot] = []
    private let memoryEveryRounds = 5

    private let llmService = LLMService()

    /// 本机 Qwen（mlx_lm.server，127.0.0.1:18943）——本地版唯一的模型来源
    private var localSettings: CloudSettings {
        CloudSettings(from: [
            "base_url": "http://127.0.0.1:18943/v1",
            "api_key": "",
            "model_name": LocalModelRuntime.modelPath,
            "stream_output": true
        ])!
    }

    var body: some View {
        VStack(spacing: 0) {
            // 消息列表
            if isLoadingMessages {
                ProgressView(T("chat.loading"))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                MessageListView(
                    messages: displayedMessages,
                    immersive: current.immersiveMode,
                    isLoading: isLoading,
                    isStreaming: isStreaming,
                    streamingText: streamingText,
                    streamingMessageId: streamingMessageId,
                    contentMaxWidth: nil,
                    onRollback: { msg in
                        Task { await rollback(to: msg) }
                    }
                )
            }

            // 错误提示
            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.horizontal)
            }

            // 输入区域
            inputBar
        }
        .navigationTitle(current.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button {
                        showEditAgent = true
                    } label: {
                        Label(T("chat.editPrompt"), systemImage: "slider.horizontal.3")
                    }
                    Button(role: .destructive) {
                        showClearConfirm = true
                    } label: {
                        Label(T("chat.clear"), systemImage: "trash")
                    }
                    Divider()
                    Button(role: .destructive) {
                        showDeleteConfirm = true
                    } label: {
                        Label(T("chat.deleteAgent"), systemImage: "person.crop.circle.badge.minus")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showEditAgent) {
            AgentEditView(agent: current, userID: userID) {
                Task { await reloadAgent() }
            }
        }
        .confirmationDialog(
            T("chat.clearTitle"),
            isPresented: $showClearConfirm,
            titleVisibility: .visible
        ) {
            Button(T("chat.clearShort"), role: .destructive) {
                Task { await clearMessages() }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("chat.clearBody"))
        }
        .confirmationDialog(
            T("chat.deleteTitle").replacingOccurrences(of: "%@", with: current.name),
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button(T("chat.deleteAgent"), role: .destructive) {
                Task { await deleteCurrentAgent() }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("chat.deleteBody"))
        }
        .background(background)
        .task {
            // 进入聊天就把本机服务拉起来，并用「和真实请求逐字相同的 system」预热前缀，第一句话也能秒回
            Task {
                await LocalModelRuntime.shared.warm()
                await LocalModelRuntime.shared.prewarm(
                    agentName: current.name,
                    systemPrompt: current.systemPrompt,
                    languageName: LanguageStore.shared.current.modelLanguageName
                )
            }
            await loadData()
        }
        .onChange(of: current.systemPrompt) { _ in
            // 改了角色设定，前缀就变了，得重新预热，否则第一次回复会退回冷启动
            Task {
                await LocalModelRuntime.shared.prewarm(
                    agentName: current.name,
                    systemPrompt: current.systemPrompt,
                    languageName: LanguageStore.shared.current.modelLanguageName
                )
            }
        }
    }

    // MARK: 加载数据
    private func loadData() async {
        async let messagesTask: () = loadMessages()
        async let memoryTask: () = loadMemory()
        _ = await [messagesTask, memoryTask]
        isLoadingMessages = false
    }

    private func loadMemory() async {
        do {
            if let mem = try await LocalStore.shared.getMemory(agentID: agent.id) {
                memorySummary = mem.summary
                processedUserCount = mem.processedUserCount
                memoryHistory = mem.history
            }
        } catch {
            print("加载记忆失败: \(error)")
        }
    }

    private func loadMessages() async {
        do {
            let dicts = try await LocalStore.shared.getMessages(agentID: agent.id)
            messages = dicts.compactMap { CloudMessage(from: $0) }
            displayedMessages = messages
        } catch {
            print("加载消息失败: \(error)")
        }
    }

    // MARK: 记忆回退（回到这句之前：记忆回快照 + 删掉这句之后的聊天记录）
    @MainActor
    private func rollback(to message: CloudMessage) async {
        guard let idx = messages.firstIndex(where: { $0.id == message.id }) else { return }
        let targetUserCount = messages[...idx].filter { $0.role == "user" }.count
        do {
            // 1. 长期记忆回到该句之前的快照
            try await LocalStore.shared.rollbackMemory(agentID: agent.id, targetUserCount: targetUserCount)
            // 2. 持久化删除该句之后的聊天记录，让 AI 真正忘掉、重进也不会回来
            try await LocalStore.shared.rollbackToMessage(agentID: agent.id, messageID: message.id)
            // 3. 本地同步截断并刷新
            messages = Array(messages[...idx])
            await loadMemory()
            displayedMessages = messages
            streamingText = ""
            isStreaming = false
        } catch {
            errorMessage = T("error.rollback") + error.localizedDescription
        }
    }

    // MARK: 清空聊天记录（同时删除全部消息和长期记忆，彻底重来；退出重进不会恢复）
    @MainActor
    private func clearMessages() async {
        do {
            try await LocalStore.shared.deleteMessages(agentID: agent.id)
            // 同时清空长期记忆，聊天和记忆一起删掉
            try await LocalStore.shared.clearMemory(agentID: agent.id)
            messages = []
            displayedMessages = []
            memorySummary = ""
            processedUserCount = 0
            memoryHistory = []
            streamingText = ""
            isStreaming = false
        } catch {
            errorMessage = T("error.clearChat") + error.localizedDescription
        }
    }

    // MARK: 编辑后刷新角色（更新标题/设定/头像）并通知列表
    @MainActor
    private func reloadAgent() async {
        do {
            let dicts = try await LocalStore.shared.getAgents(userID: userID)
            if let updated = dicts.compactMap(CloudAgent.init(from:)).first(where: { $0.id == agent.id }) {
                agentOverride = updated
            }
            onAgentUpdated?()
        } catch {
            print("刷新角色失败: \(error)")
        }
    }

    // MARK: 删除当前角色（角色 + 聊天 + 记忆），再通知父级返回列表
    @MainActor
    private func deleteCurrentAgent() async {
        do {
            try await LocalStore.shared.deleteAgent(agentID: agent.id)
            onAgentDeleted?()
        } catch {
            errorMessage = T("error.deleteAgent") + error.localizedDescription
        }
    }

    // MARK: 背景
    @ViewBuilder
    private var background: some View {
        if current.immersiveMode, let avatar = current.avatarImage {
            avatar
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .overlay(.ultraThinMaterial.opacity(0.3))
        } else {
            Color(NSColor.windowBackgroundColor)
        }
    }

    // MARK: 输入栏
    private var inputBar: some View {
        HStack {
            HStack(spacing: 12) {
                // 文本输入
                TextField(T("chat.placeholder"), text: $inputText, axis: .vertical)
                    .textFieldStyle(.plain)
                    .padding(10)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
                    .lineLimit(1...5)
                    .onSubmit {
                        Task { await sendMessage() }
                    }
                    .onKeyPress(.return) {
                        Task { await sendMessage() }
                        return .handled
                    }

                // 发送按钮
                Button {
                    Task { await sendMessage() }
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title2)
                }
                .disabled(inputText.trimmingCharacters(in: .whitespaces).isEmpty || isLoading)
            }
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial)
    }

    // MARK: 发送消息
    @MainActor
    private func sendMessage() async {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isLoading else { return }
        inputText = ""
        errorMessage = nil
        await sendLocalText(text, settings: localSettings)
    }

    @MainActor
    private func sendLocalText(_ text: String, settings: CloudSettings) async {
        isLoading = true
        isStreaming = true
        streamingText = ""
        let userIDLocal = UUID().uuidString
        let assistantIDLocal = UUID().uuidString
        func temporary(_ id: String, _ role: String, _ content: String) -> CloudMessage {
            CloudMessage(from: ["id": id, "agent_id": agent.id, "user_id": userID, "role": role, "content": content])!
        }
        let userMessage = temporary(userIDLocal, "user", text)
        let assistantMessage = temporary(assistantIDLocal, "assistant", "")
        messages.append(userMessage)
        displayedMessages.append(userMessage)
        let history = messages.map { ChatMessageData(role: $0.role, content: $0.content) }
        messages.append(assistantMessage)
        displayedMessages.append(assistantMessage)
        streamingMessageId = assistantIDLocal
        let saveUser = Task { try await LocalStore.shared.addMessage(agentID: agent.id, userID: userID, role: "user", content: text) }
        let buffer = StreamBuffer()
        let flusher = Task { @MainActor in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(30))
                let chunk = buffer.flush()
                if !chunk.isEmpty { streamingText += chunk }
            }
        }
        defer { flusher.cancel() }
        do {
            try await LocalModelRuntime.shared.start()
            let langName = LanguageStore.shared.current.modelLanguageName
            // 和 prewarm 用同一个函数拼，保证前缀逐字一致，提示词缓存才命中
            let roleplayPrompt = roleplaySystemPrompt(
                agentName: current.name,
                systemPrompt: current.systemPrompt,
                languageName: langName
            )
            try await llmService.streamMessage(systemPrompt: roleplayPrompt, agentTemperature: current.temperature, settings: settings, history: history, memorySummary: memorySummary, extraSystem: nil) { buffer.append($0) }
            flusher.cancel()
            streamingText += buffer.flush()
            let reply = streamingText
            if let index = messages.firstIndex(where: { $0.id == assistantIDLocal }) { messages[index].content = reply }
            if let index = displayedMessages.firstIndex(where: { $0.id == assistantIDLocal }) { displayedMessages[index].content = reply }
            streamingMessageId = nil
            let savedUser = try await saveUser.value
            if let saved = CloudMessage(from: savedUser) {
                if let index = messages.firstIndex(where: { $0.id == userIDLocal }) { messages[index] = saved }
                if let index = displayedMessages.firstIndex(where: { $0.id == userIDLocal }) { displayedMessages[index] = saved }
            }
            let savedReply = try await LocalStore.shared.addMessage(agentID: agent.id, userID: userID, role: "assistant", content: reply)
            if let saved = CloudMessage(from: savedReply) {
                if let index = messages.firstIndex(where: { $0.id == assistantIDLocal }) { messages[index] = saved }
                if let index = displayedMessages.firstIndex(where: { $0.id == assistantIDLocal }) { displayedMessages[index] = saved }
            }
            isLoading = false
            isStreaming = false
            Task { await maybeIntegrateMemory(settings: settings) }
        } catch {
            _ = try? await saveUser.value
            errorMessage = T("error.reply") + friendlyLocalError(error)
            isLoading = false
            isStreaming = false
            streamingMessageId = nil
        }
    }

    /// 本地模式常见故障换成能直接照着做的提示
    private func friendlyLocalError(_ error: Error) -> String {
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .cannotConnectToHost, .cannotFindHost,
                 .timedOut, .networkConnectionLost, .dnsLookupFailed:
                return T("error.connect")
            case .appTransportSecurityRequiresSecureConnection:
                return T("error.policy")
            default:
                break
            }
        }
        return error.localizedDescription
    }

    /// 每满 memoryEveryRounds 轮用户发言，把旧摘要 + 新对话整合成新记忆并落库
    @MainActor
    private func maybeIntegrateMemory(settings: CloudSettings) async {
        let userCount = messages.filter { $0.role == "user" }.count
        guard userCount - processedUserCount >= memoryEveryRounds else { return }

        // 取出自上次整合以来的用户发言及其后的回复
        let userIndices = messages.indices.filter { messages[$0].role == "user" }
        guard userIndices.count >= processedUserCount + memoryEveryRounds,
              userIndices.indices.contains(processedUserCount) else { return }
        let startIndex = userIndices[processedUserCount]
        let newTurns = messages[startIndex...].map {
            ChatMessageData(role: $0.role, content: $0.content)
        }

        do {
            // 整合前把旧状态存成快照，供记忆回退
            var snaps = memoryHistory
            snaps.append(MemorySnapshot(
                summary: memorySummary,
                processedUserCount: processedUserCount,
                boundaryMessageId: messages[startIndex].id,
                updatedAt: Date()
            ))
            if snaps.count > 30 { snaps = Array(snaps.suffix(30)) }
            memoryHistory = snaps

            let newSummary = try await llmService.summarizeMemory(
                settings: settings,
                existingSummary: memorySummary,
                turns: Array(newTurns)
            )
            memorySummary = newSummary
            processedUserCount = userCount
            try await LocalStore.shared.saveMemory(
                agentID: agent.id,
                userID: userID,
                summary: newSummary,
                processedUserCount: userCount,
                history: snaps
            )
        } catch {
            print("记忆整合失败: \(error)")
        }
    }
}

// MARK: 流式文本缓冲（线程安全，网络线程写、主线程按节奏取）
final class StreamBuffer: @unchecked Sendable {
    private var text = ""
    private let lock = NSLock()

    func append(_ s: String) {
        lock.lock(); defer { lock.unlock() }
        text += s
    }

    /// 取出并清空当前累积的文本
    func flush() -> String {
        lock.lock(); defer { lock.unlock() }
        let t = text
        text = ""
        return t
    }
}

// MARK: 消息气泡
struct MessageBubble: View {
    let content: String
    let role: MessageRole
    let immersive: Bool
    var isStreaming: Bool = false

    init(content: String, role: MessageRole, immersive: Bool, isStreaming: Bool = false) {
        self.content = content
        self.role = role
        self.immersive = immersive
        self.isStreaming = isStreaming
    }

    var body: some View {
        HStack {
            if role == .user {
                Spacer(minLength: 60)
            }

            Text(content)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(bubbleBackground)
                .foregroundStyle(textColor)
                .clipShape(RoundedRectangle(cornerRadius: 18))

            if role == .assistant {
                Spacer(minLength: 60)
            }
        }
    }

    private var bubbleBackground: some ShapeStyle {
        if role == .user {
            return AnyShapeStyle(.tint)
        } else {
            return AnyShapeStyle(.ultraThinMaterial)
        }
    }

    private var textColor: Color {
        if role == .user {
            return .white
        } else {
            return .primary
        }
    }
}

// MARK: - 消息列表子视图
struct MessageListView: View {
    let messages: [CloudMessage]
    let immersive: Bool
    let isLoading: Bool
    let isStreaming: Bool
    let streamingText: String
    var streamingMessageId: String? = nil
    var contentMaxWidth: CGFloat? = nil
    var onRollback: ((CloudMessage) -> Void)? = nil

    // 是否停在底部：停在底部才自动跟随新消息；上翻读历史时不拉回
    @State private var atBottom = true
    private let snapTolerance: CGFloat = 80

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    messageContent
                    // 底部锚点：滚动到这里即到达最新一条消息
                    Color.clear.frame(height: 1).id("bottom")
                }
                .padding()
                .frame(maxWidth: contentMaxWidth ?? .infinity)
                .frame(maxWidth: .infinity)
            }
            .onScrollGeometryChange(for: Bool.self) { geo in
                nearBottom(geo)
            } action: { _, near in
                atBottom = near
            }
            .onChange(of: messages.count) { _, _ in
                scrollToBottom(proxy: proxy, retry: true)
            }
            .onChange(of: streamingText) { _, _ in
                // streamingText 已按 60ms 节流，这里无动画跟随即可
                if atBottom {
                    proxy.scrollTo("bottom", anchor: .bottom)
                }
            }
            .onChange(of: isLoading) { _, _ in
                // 「正在输入」气泡的出现/消失同样会改变内容高度
                scrollToBottom(proxy: proxy, retry: true)
            }
            .onAppear {
                // 打开聊天时直接定位到底部（无动画，避免看到从顶部滚下来）
                scrollToBottom(proxy: proxy, animated: false, retry: true)
            }
            .overlay(alignment: .bottomTrailing) {
                // 上翻离开底部时，提供一键回到底部
                if !atBottom {
                    Button {
                        scrollToBottom(proxy: proxy, animated: true, retry: true)
                    } label: {
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.tint)
                            .padding(6)
                    }
                    .padding(16)
                    .help(T("chat.backToBottom"))
                }
            }
        }
    }

    /// 判断当前是否停在底部：内容底部与可视区底部的距离在阈值内
    private func nearBottom(_ geo: ScrollGeometry) -> Bool {
        let distanceFromBottom = geo.contentSize.height - geo.contentOffset.y - geo.containerSize.height
        return distanceFromBottom < snapTolerance
    }

    @ViewBuilder
    private var messageContent: some View {
        ForEach(messages) { msg in
            // 正在流式输出的那条气泡，直接渲染实时文字
            let shown = (msg.id == streamingMessageId) ? streamingText : msg.content
            MessageBubble(
                content: shown,
                role: msg.messageRole,
                immersive: immersive
            )
            .id(msg.id)
            .contextMenu {
                Button {
                    onRollback?(msg)
                } label: {
                    Label(T("chat.rollback"), systemImage: "clock.arrow.circlepath")
                }
            }
        }

        if isLoading && !isStreaming && streamingMessageId == nil {
            HStack {
                HStack(spacing: 4) {
                    ForEach(0..<3) { i in
                        Circle()
                            .fill(Color.gray)
                            .frame(width: 8, height: 8)
                            .opacity(0.5)
                    }
                }
                .padding(12)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                Spacer()
            }
            .id("typing")
        }
    }

    /// 滚动到最新一条消息。
    ///
    /// 关键点：不能在触发本次更新的那一帧里直接 `scrollTo`。
    /// LazyVStack 此刻还没算出新增气泡的高度，底部锚点仍停在「旧的底部」，
    /// 滚过去看着就跟没滚动一样——这就是「发完消息不自动下滑」的成因。
    /// 所以先推迟到下一个主线程循环（布局已完成）再滚；
    /// `retry` 用于新消息这类离散场景，再补一次，覆盖首帧高度尚未稳定的情况。
    /// 流式输出不传 `retry`，否则每小段都会排两次滚动。
    private func scrollToBottom(proxy: ScrollViewProxy, animated: Bool = true, retry: Bool = false) {
        let perform = {
            if animated {
                withAnimation(.easeOut(duration: 0.2)) {
                    proxy.scrollTo("bottom", anchor: .bottom)
                }
            } else {
                proxy.scrollTo("bottom", anchor: .bottom)
            }
        }
        DispatchQueue.main.async(execute: perform)
        if retry {
            // 离散新消息：首帧高度可能还没稳，补两次延迟滚动，覆盖 Mac 上布局偏晚
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12, execute: perform)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.28, execute: perform)
        }
    }
}
