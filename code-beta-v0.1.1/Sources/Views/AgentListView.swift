import SwiftUI

struct AgentListView: View {
    /// 没有账号系统了，固定用本地用户标识
    private let userID = LocalStore.userID

    @State private var agents: [CloudAgent] = []
    @State private var showingNewAgent = false
    @State private var editingAgent: CloudAgent?
    @State private var selectedAgent: CloudAgent?
    @State private var showingSettings = false
    @State private var isLoading = true
    @State private var hiddenAgentIDs: Set<String> = []
    @State private var showingHiddenAgents = false
    private var visibleAgents: [CloudAgent] { agents.filter { !hiddenAgentIDs.contains($0.id) } }
    private var hiddenAgents: [CloudAgent] { agents.filter { hiddenAgentIDs.contains($0.id) } }
    private var hiddenKey: String { "hiddenAgentIDs." + userID }

    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    private var columns: [GridItem] {
        if horizontalSizeClass == .regular {
            return [GridItem(.adaptive(minimum: 160), spacing: 16)]
        } else {
            return [GridItem(.adaptive(minimum: 140), spacing: 12)]
        }
    }
    #else
    private let columns = [GridItem(.flexible(), spacing: 20), GridItem(.flexible(), spacing: 20), GridItem(.flexible(), spacing: 20)]
    #endif

    var body: some View {
        rootNavigation
            .sheet(isPresented: $showingNewAgent) {
                AgentEditView(agent: nil, userID: userID) {
                    Task { await loadAgents() }
                }
            }
            .sheet(item: $editingAgent) { agent in
                AgentEditView(agent: agent, userID: userID) {
                    Task { await loadAgents() }
                }
            }
            .sheet(isPresented: $showingHiddenAgents) {
                NavigationStack {
                    Group {
                        if hiddenAgents.isEmpty {
                            ContentUnavailableView(T("agents.hiddenEmpty"), systemImage: "eye.slash")
                        } else {
                            List(hiddenAgents) { agent in
                                HStack {
                                    Text(agent.name)
                                    Spacer()
                                    Button(T("common.restore")) { setHidden(agent, false) }
                                }
                            }
                        }
                    }
                    .navigationTitle(T("agents.hiddenTitle"))
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(T("common.done")) { showingHiddenAgents = false }
                        }
                    }
                }
                #if os(macOS)
                .frame(minWidth: 380, minHeight: 300)
                #endif
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
    }

    // 大屏（iPhone Duo 展开 / iPad）：双栏；普通 iPhone / Mac：单栏推入
    @ViewBuilder
    private var rootNavigation: some View {
        #if os(iOS)
        if horizontalSizeClass == .regular {
            NavigationSplitView {
                sidebarContent
            } detail: {
                detailContent
            }
        } else {
            NavigationStack {
                sidebarContent
                    .navigationDestination(item: $selectedAgent) { agent in
                        ChatView(
                            agent: agent,
                            userID: userID,
                            onAgentDeleted: {
                                selectedAgent = nil
                                Task { await loadAgents() }
                            },
                            onAgentUpdated: {
                                Task { await loadAgents() }
                            }
                        )
                    }
            }
        }
        #else
        NavigationStack {
            sidebarContent
                .navigationDestination(item: $selectedAgent) { agent in
                    ChatView(
                        agent: agent,
                        userID: userID,
                        onAgentDeleted: {
                            selectedAgent = nil
                            Task { await loadAgents() }
                        },
                        onAgentUpdated: {
                            Task { await loadAgents() }
                        }
                    )
                }
        }
        #endif
    }

    #if os(iOS)
    @ViewBuilder
    private var detailContent: some View {
        if let agent = selectedAgent {
            ChatView(
                agent: agent,
                userID: userID,
                onAgentDeleted: {
                    selectedAgent = nil
                    Task { await loadAgents() }
                },
                onAgentUpdated: {
                    Task { await loadAgents() }
                }
            )
        } else {
            ContentUnavailableView(
                T("agents.select"),
                systemImage: "bubble.left.and.bubble.right",
                description: Text(T("agents.selectDesc"))
            )
        }
    }
    #endif

    // 侧边栏 / 主列表内容（双栏与单栏共用）
    private var sidebarContent: some View {
        ScrollView {
            if isLoading {
                ProgressView(T("common.loading"))
                    .padding(.top, 100)
                    .frame(maxWidth: .infinity)
            } else if agents.isEmpty {
                emptyState
                    .frame(maxWidth: .infinity)
            } else if visibleAgents.isEmpty {
                ContentUnavailableView(T("agents.allHiddenTitle"), systemImage: "eye.slash", description: Text(T("agents.allHiddenBody")))
                    .padding(.top, 100)
            } else {
                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(visibleAgents) { agent in
                        AgentCardView(agent: agent)
                            .onTapGesture {
                                selectedAgent = agent
                            }
                            .contextMenu {
                                Button(T("common.edit")) { editingAgent = agent }
                                Button(T("common.hide")) { setHidden(agent, true) }
                                Button(T("common.delete"), role: .destructive) {
                                    Task { await deleteAgent(agent) }
                                }
                            }
                    }
                }
                .padding(30)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle(T("agents.title"))
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #else
        .toolbarBackground(.hidden, for: .windowToolbar)
        #endif
        .toolbar {
            #if os(iOS)
            ToolbarItem(placement: .navigationBarLeading) {
                HStack(spacing: 12) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            #else
            ToolbarItem(placement: .navigation) {
                HStack(spacing: 10) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .help(T("agents.settingsHelp"))
                }
            }
            #endif
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingHiddenAgents = true
                } label: {
                    Image(systemName: "eye.slash")
                }
                .help(T("agents.hiddenHelp"))
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingNewAgent = true
                } label: {
                    Image(systemName: "plus")
                }
                .disabled(agents.count >= 50)
            }
        }
        .background(backgroundView)
        #if os(iOS)
        .toolbarBackground(.black, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        #endif
        #if os(macOS)
        .frame(minWidth: 700, minHeight: 500)
        #endif
        .task {
            hiddenAgentIDs = Set(UserDefaults.standard.stringArray(forKey: hiddenKey) ?? [])
            await loadAgents()
        }
    }

    private func setHidden(_ agent: CloudAgent, _ hidden: Bool) {
        if hidden {
            hiddenAgentIDs.insert(agent.id)
            if selectedAgent?.id == agent.id { selectedAgent = nil }
        } else {
            hiddenAgentIDs.remove(agent.id)
        }
        UserDefaults.standard.set(Array(hiddenAgentIDs), forKey: hiddenKey)
    }

    private func loadAgents() async {
        isLoading = true
        do {
            let dicts = try await LocalStore.shared.getAgents(userID: userID)
            agents = dicts.compactMap { CloudAgent(from: $0) }
        } catch {
            print("加载智能体失败: \(error)")
        }
        isLoading = false
    }

    private func deleteAgent(_ agent: CloudAgent) async {
        do {
            try await LocalStore.shared.deleteAgent(agentID: agent.id)
            agents.removeAll { $0.id == agent.id }
        } catch {
            print("删除智能体失败: \(error)")
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.crop.circle.badge.plus")
                .font(.system(size: 60))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.tint)
            Text(T("agents.emptyTitle"))
                .font(.headline)
            Text(T("agents.emptyBody"))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 100)
    }

    @ViewBuilder
    private var backgroundView: some View {
        #if os(iOS)
        Color.black
            .ignoresSafeArea()
        #else
        Color.black
            .ignoresSafeArea()
        #endif
    }
}

struct AgentCardView: View {
    let agent: CloudAgent

    var body: some View {
        VStack(spacing: 12) {
            // 头像
            Group {
                if let avatar = agent.avatarImage {
                    avatar
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        Circle()
                            .fill(.tint.opacity(0.2))
                        Text(String(agent.name.prefix(1)))
                            .font(.title)
                            .bold()
                    }
                }
            }
            .frame(width: 80, height: 80)
            .clipShape(Circle())
            .overlay(Circle().stroke(.ultraThinMaterial, lineWidth: 2))

            Text(agent.name)
                .font(.subheadline)
                .bold()
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .glassShadow()
    }
}

// 玻璃阴影修饰符
struct GlassShadow: ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func glassShadow() -> some View {
        modifier(GlassShadow())
    }
}
