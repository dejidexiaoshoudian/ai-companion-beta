import Foundation

/// 首次启动的「安装本地模型」流程。
///
/// 应用里自带两个压缩包（模型 + LLM 运行环境），所谓「下载」其实就是把它们解到本机：
/// - `model.zip`  → `~/AICompanion All/Models/Qwen2.5-7B-Instruct-4bit`
/// - `llm.zip`    → `~/Library/Application Support/AICompanionLite/Runtime/`（`python/` + `venv/`）
///
/// 运行时是自带 Python 的独立环境，不依赖系统或 Homebrew 里的 Python；
/// 解开后会把 `venv/pyvenv.cfg` 和 `venv/bin/python*` 指向解压出来的那份 Python。
///
/// 压缩包优先从 App 包内找（`Contents/Resources/LocalModel/`），找不到再看
/// `~/AICompanion All/Models/_pkg/`，方便开发时不用每次都塞进 App。
@MainActor
final class ModelInstaller: ObservableObject {
    static let shared = ModelInstaller()

    enum Status: Equatable {
        case pending
        case running
        case done
        case missing
        case failed(String)
    }

    struct Item: Identifiable {
        let id: String
        let archiveName: String
        let destination: URL
        let checkPath: URL
        let expectedBytes: Int64
        let titleKey: String
        var status: Status = .pending
        var progress: Double = 0
    }

    static let home = FileManager.default.homeDirectoryForCurrentUser
    static let modelsRoot = home.appendingPathComponent("AICompanion All/Models", isDirectory: true)
    static let modelDir = modelsRoot.appendingPathComponent("Qwen2.5-7B-Instruct-4bit", isDirectory: true)
    /// 运行时解到 App 的数据目录里，和角色数据放一起（App 自己有写权限，不需要管理员）
    static let llmRoot = localRuntimeRoot
    static let pythonDir = llmRoot.appendingPathComponent("python", isDirectory: true)
    static let venvDir = llmRoot.appendingPathComponent("venv", isDirectory: true)
    /// 开发时把压缩包放这里的备用位置
    static let fallbackDir = modelsRoot.appendingPathComponent("_pkg", isDirectory: true)

    private static let doneKey = "app.setup.done"

    @Published var items: [Item] = []
    @Published var running = false
    @Published var finished = false
    @Published var errorText: String?
    /// 这道门是否已经走过（RootView 靠它切到主界面）
    /// 除了看记录，还要确认文件真的还在——用户手动删了模型，应该重新走一遍安装。
    @Published var gatePassed: Bool = ModelInstaller.shouldEnterApp

    /// 只有「记录说装过」且「文件确实在」才直接进主界面
    static var shouldEnterApp: Bool {
        let forced = ProcessInfo.processInfo.arguments.contains("--force-setup")
        return isDone && allInstalled && !forced
    }

    private init() {
        items = [
            Item(
                id: "model",
                archiveName: "model.zip",
                destination: Self.modelsRoot,
                checkPath: Self.modelDir.appendingPathComponent("model.safetensors"),
                expectedBytes: 4_300_000_000,
                titleKey: "setup.item.model"
            ),
            Item(
                id: "llm",
                archiveName: "llm.zip",
                destination: Self.llmRoot,
                checkPath: Self.venvDir.appendingPathComponent("bin/python"),
                expectedBytes: 600_000_000,
                titleKey: "setup.item.llm"
            )
        ]
        for index in items.indices {
            if FileManager.default.fileExists(atPath: items[index].checkPath.path) {
                items[index].status = .done
                items[index].progress = 1
            }
        }
        Self.repairVenv(at: Self.llmRoot)
    }

    /// 全部就位了吗（不看 UserDefaults）
    static var allInstalled: Bool {
        FileManager.default.fileExists(atPath: modelDir.appendingPathComponent("model.safetensors").path)
            && FileManager.default.fileExists(atPath: venvDir.appendingPathComponent("bin/python").path)
    }

    /// 是否已经走过这道门
    static var isDone: Bool {
        UserDefaults.standard.bool(forKey: doneKey)
    }

    static func markDone() {
        UserDefaults.standard.set(true, forKey: doneKey)
    }

    static func reset() {
        UserDefaults.standard.removeObject(forKey: doneKey)
    }

    /// 用户点「继续」：记下这道门走过了，顺便让模型服务重新拉起来
    func complete() {
        Self.markDone()
        gatePassed = true
        LocalModelRuntime.shared.bootstrap()
    }

    /// 找到压缩包：先看 App 包内，再看开发目录
    static func archiveURL(named name: String) -> URL? {
        if let bundled = Bundle.main.url(forResource: name, withExtension: nil, subdirectory: "LocalModel") {
            return bundled
        }
        let fallback = fallbackDir.appendingPathComponent(name)
        if FileManager.default.fileExists(atPath: fallback.path) { return fallback }
        return nil
    }

    /// 压缩包里的 venv 是在别处建的，`pyvenv.cfg` 里写的是那台机器的路径。
    /// 解到本机后必须改成这台机器上的真实路径，并把 `bin/python*` 重新链到解出来的 Python，
    /// 否则 venv 里的 python 会去找一个不存在的解释器。重复调用没有副作用。
    static func repairVenv(at root: URL) {
        let fm = FileManager.default
        let venv = root.appendingPathComponent("venv", isDirectory: true)
        let python = root.appendingPathComponent("python/bin/python3.12")
        guard fm.fileExists(atPath: python.path) else { return }

        let cfg = """
        home = \(root.appendingPathComponent("python/bin").path)
        include-system-site-packages = false
        executable = \(python.path)
        version = 3.12.16

        """
        try? cfg.write(to: venv.appendingPathComponent("pyvenv.cfg"), atomically: true, encoding: .utf8)

        let binDir = venv.appendingPathComponent("bin")
        let links: [(String, String)] = [
            ("python3.12", "../../python/bin/python3.12"),
            ("python3", "python3.12"),
            ("python", "python3.12")
        ]
        for (name, dest) in links {
            let path = binDir.appendingPathComponent(name).path
            try? fm.removeItem(atPath: path)
            try? fm.createSymbolicLink(atPath: path, withDestinationPath: dest)
        }
    }

    /// 开始安装。已经装好的项直接跳过，缺压缩包就报缺。
    func start() async {
        guard !running else { return }
        running = true
        errorText = nil
        finished = false
        Self.repairVenv(at: Self.llmRoot)

        for index in items.indices {
            if FileManager.default.fileExists(atPath: items[index].checkPath.path) {
                items[index].status = .done
                items[index].progress = 1
                continue
            }
            guard let archive = Self.archiveURL(named: items[index].archiveName) else {
                items[index].status = .missing
                errorText = T("setup.missing")
                running = false
                return
            }
            items[index].status = .running
            items[index].progress = 0
            do {
                try await unpack(archive: archive, into: items[index].destination, itemIndex: index)
                if items[index].id == "llm" { Self.repairVenv(at: Self.llmRoot) }
                items[index].status = .done
                items[index].progress = 1
            } catch {
                items[index].status = .failed(error.localizedDescription)
                errorText = T("setup.error") + error.localizedDescription
                running = false
                return
            }
        }

        running = false
        finished = true
        Self.markDone()
    }

    /// 用系统的 ditto 解开 zip，边解边按目标目录体积报进度
    private func unpack(archive: URL, into destination: URL, itemIndex: Int) async throws {
        let fm = FileManager.default
        try? fm.createDirectory(at: destination, withIntermediateDirectories: true)

        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        task.arguments = ["-x", "-k", archive.path, destination.path]
        let errorPipe = Pipe()
        task.standardError = errorPipe
        task.standardOutput = FileHandle.nullDevice

        // 边解边按目标目录体积报进度
        let dest = destination
        let expected = items[itemIndex].expectedBytes
        let monitor = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(1200))
                if Task.isCancelled { break }
                let size = await Task.detached { Self.directorySize(dest) }.value
                let ratio = min(1, Double(size) / Double(max(expected, 1)))
                self?.items[itemIndex].progress = ratio
            }
        }

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            task.terminationHandler = { _ in continuation.resume() }
            do {
                try task.run()
            } catch {
                continuation.resume(throwing: error)
            }
        }
        monitor.cancel()

        if task.terminationStatus != 0 {
            let data = errorPipe.fileHandleForReading.readDataToEndOfFile()
            let message = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            throw NSError(
                domain: "ModelInstaller",
                code: Int(task.terminationStatus),
                userInfo: [NSLocalizedDescriptionKey: message.isEmpty ? "ditto exit \(task.terminationStatus)" : message]
            )
        }

        // 解压完再确认一次关键文件真的在
        guard fm.fileExists(atPath: items[itemIndex].checkPath.path) else {
            throw NSError(
                domain: "ModelInstaller",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "archive content mismatch: \(items[itemIndex].checkPath.lastPathComponent)"]
            )
        }
    }

    private nonisolated static func directorySize(_ url: URL) -> Int64 {
        guard let enumerator = FileManager.default.enumerator(
            at: url,
            includingPropertiesForKeys: [.fileSizeKey, .isRegularFileKey],
            options: [.skipsHiddenFiles]
        ) else { return 0 }
        var total: Int64 = 0
        for case let file as URL in enumerator {
            let values = try? file.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey])
            if values?.isRegularFile == true, let size = values?.fileSize {
                total += Int64(size)
            }
        }
        return total
    }
}
