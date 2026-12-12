import SwiftUI
import PhotosUI

struct AgentEditView: View {
    @Environment(\.dismiss) private var dismiss

    let agent: CloudAgent?
    let userID: String
    let onSaved: () -> Void

    @State private var name = ""
    @State private var systemPrompt = ""
    @State private var temperature: Double = 0.8
    @State private var immersiveMode = false
    @State private var avatarItem: PhotosPickerItem?
    @State private var avatarData: Data?
    @State private var isSaving = false
    @State private var memorySummary = ""
    @State private var memorySnapshotCount = 0
    @State private var isClearingMemory = false

    private var isEditing: Bool { agent != nil }

    var body: some View {
        NavigationStack {
            Form {
                // MARK: 头像
                Section {
                    HStack {
                        Spacer()
                        PhotosPicker(selection: $avatarItem, matching: .images) {
                            avatarView
                        }
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }

                // MARK: 基本信息
                Section(T("edit.basic")) {
                    TextField(T("edit.name"), text: $name)
                }

                // MARK: 角色设定
                Section(T("edit.prompt")) {
                    TextEditor(text: $systemPrompt)
                        .frame(minHeight: 150)
                }

                // MARK: 个性化参数
                Section(T("edit.custom")) {
                    VStack(alignment: .leading) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(T("edit.temperature"))
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer()
                            Text(String(format: "%.1f", temperature))
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $temperature, in: 0...2, step: 0.1)
                    }

                    glassToggle(title: T("edit.immersive"), isOn: $immersiveMode, icon: "photo.fill")
                }

                // MARK: 角色记忆（仅编辑已有智能体时显示）
                if isEditing {
                    Section(T("edit.memory")) {
                        if memorySummary.isEmpty {
                            Text(T("edit.memoryEmpty"))
                                .foregroundStyle(.secondary)
                        } else {
                            ScrollView {
                                Text(memorySummary)
                                    .font(.callout)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .frame(minHeight: 80, maxHeight: 160)
                            Text(T("edit.memorySnapshots").replacingOccurrences(of: "%d", with: "\(memorySnapshotCount)"))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Button(role: .destructive) {
                            Task { await clearMemory() }
                        } label: {
                            HStack {
                                Label(T("edit.clearMemory"), systemImage: "trash")
                                if isClearingMemory { Spacer(); ProgressView() }
                            }
                        }
                        .disabled(memorySummary.isEmpty || isClearingMemory)
                    }
                }

                // MARK: 提示
                Section {
                    Label(T("edit.note"), systemImage: "info.circle")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(isEditing ? T("edit.editTitle") : T("edit.newTitle"))
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        Task { await save() }
                    } label: {
                        if isSaving {
                            ProgressView()
                        } else {
                            Text(T("common.save")).bold()
                        }
                    }
                    .disabled(name.isEmpty || isSaving)
                }
            }
            .onAppear {
                loadData()
                Task { await loadMemory() }
            }
            .onChange(of: avatarItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        avatarData = data
                    }
                }
            }
        }
    }

    // MARK: 头像视图
    private var avatarView: some View {
        Group {
            if let data = avatarData, let platformImage = PlatformImage(data: data) {
                #if os(iOS)
                Image(uiImage: platformImage)
                    .resizable()
                    .scaledToFill()
                #else
                Image(nsImage: platformImage)
                    .resizable()
                    .scaledToFill()
                #endif
            } else if let existing = agent?.avatarImage {
                existing
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                    Image(systemName: "camera.fill")
                        .font(.title)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(width: 100, height: 100)
        .clipShape(Circle())
        .overlay(Circle().stroke(.ultraThinMaterial, lineWidth: 3))
    }

    // MARK: Liquid Glass Toggle
    private func glassToggle(title: String, isOn: Binding<Bool>, icon: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Image(systemName: icon)
                .foregroundStyle(.tint)
                .frame(width: 28)
            Text(title)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
            Toggle("", isOn: isOn)
                .toggleStyle(.switch)
                .labelsHidden()
        }
        .padding(.vertical, 4)
    }

    // MARK: 加载数据
    private func loadData() {
        if let agent = agent {
            name = agent.name
            systemPrompt = agent.systemPrompt
            temperature = agent.temperature >= 0 ? agent.temperature : 0.8
            immersiveMode = agent.immersiveMode
            if let avatarBase64 = agent.avatarData {
                avatarData = Data(base64Encoded: avatarBase64)
            }
        }
    }

    private func loadMemory() async {
        guard let agentID = agent?.id else { return }
        if let mem = try? await LocalStore.shared.getMemory(agentID: agentID) {
            memorySummary = mem.summary
            memorySnapshotCount = mem.history.count
        }
    }

    private func clearMemory() async {
        guard let agentID = agent?.id else { return }
        isClearingMemory = true
        defer { isClearingMemory = false }
        do {
            try await LocalStore.shared.clearMemory(agentID: agentID)
            memorySummary = ""
            memorySnapshotCount = 0
        } catch {
            print("清空记忆失败: \(error)")
        }
    }

    // MARK: 保存
    private func save() async {
        isSaving = true
        defer { isSaving = false }

        let avatarBase64 = avatarData?.base64EncodedString()

        do {
            if let agent = agent {
                // 更新
                try await LocalStore.shared.updateAgent(
                    agentID: agent.id,
                    name: name,
                    systemPrompt: systemPrompt,
                    avatarData: avatarBase64,
                    temperature: temperature,
                    immersiveMode: immersiveMode
                )
            } else {
                // 新建
                _ = try await LocalStore.shared.createAgent(
                    userID: userID,
                    name: name,
                    systemPrompt: systemPrompt,
                    avatarData: avatarBase64,
                    temperature: temperature,
                    immersiveMode: immersiveMode,
                    sortOrder: 0
                )
            }
            onSaved()
            dismiss()
        } catch {
            print("保存失败: \(error)")
        }
    }
}

// MARK: - 跨平台输入修饰符（macOS 无 autocapitalization）
extension View {
    @ViewBuilder
    func noAutocapitalization() -> some View {
        #if os(iOS)
        self.autocapitalization(.none)
            .disableAutocorrection(true)
        #else
        self
        #endif
    }
}
