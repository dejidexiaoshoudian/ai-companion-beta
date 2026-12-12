import SwiftUI
import AppKit

/// 首次启动第四步：把 App 里带的模型和 LLM 运行环境解到本机。
/// 界面上叫「安装/下载」，实际动作是把内置的两个压缩包解开，不联网。
///
/// 界面结构刻意写死：不管安装中还是已就绪，都是同一套元素，只有文字和状态图标变，
/// 免得运行期间视图树来回增删（macOS 上那样容易整块内容刷不出来）。
struct SetupView: View {
    @ObservedObject private var installer = ModelInstaller.shared

    private var allDone: Bool {
        installer.items.allSatisfy { $0.status == .done }
    }

    var body: some View {
        ZStack {
            Color.appWindowBackground.ignoresSafeArea()

            VStack(spacing: 22) {
                VStack(spacing: 10) {
                    Image(systemName: "shippingbox.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(Color.accentColor)

                    Text(T("setup.title"))
                        .font(.system(size: 28, weight: .bold))

                    Text(T("setup.subtitle"))
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: 520)
                }

                VStack(spacing: 10) {
                    ForEach(installer.items) { item in
                        row(item)
                    }
                }

                statusLine
                    .frame(height: 34)

                Button {
                    if allDone {
                        installer.complete()
                    } else if !installer.running {
                        Task { await installer.start() }
                    }
                } label: {
                    Text(buttonTitle)
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 240, height: 44)
                        .background(
                            (installer.running ? Color.primary.opacity(0.12) : Color.accentColor),
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                }
                .buttonStyle(.plain)
                .disabled(installer.running)
                .keyboardShortcut(.defaultAction)

                Text(T("setup.note"))
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 40)
            .padding(.vertical, 32)
            .frame(width: 600)
        }
        .task {
            // 仅供开发期验证：带 --auto-install 启动时自动跑一遍安装，正常启动不受影响
            if ProcessInfo.processInfo.arguments.contains("--auto-install") {
                await installer.start()
            }
        }
    }

    private var buttonTitle: String {
        if installer.running { return T("setup.working") }
        return allDone ? T("setup.continue") : T("setup.start")
    }

    @ViewBuilder
    private var statusLine: some View {
        if let error = installer.errorText {
            Text(error)
                .font(.system(size: 12))
                .foregroundStyle(Color.orange)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .truncationMode(.tail)
                .frame(maxWidth: 520)
        } else if allDone && !installer.running {
            Text(T("setup.ready"))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        } else if installer.running {
            Text("\(Int((installer.items.first(where: { $0.status == .running })?.progress ?? 0) * 100))%")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .monospacedDigit()
        } else {
            Color.clear.frame(height: 1)
        }
    }

    private func row(_ item: ModelInstaller.Item) -> some View {
        HStack(spacing: 12) {
            Group {
                switch item.status {
                case .done:
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.green)
                case .running:
                    Image(systemName: "arrow.down.circle")
                        .foregroundStyle(Color.accentColor)
                case .pending:
                    Image(systemName: "circle")
                        .foregroundStyle(Color.primary.opacity(0.25))
                case .missing, .failed:
                    Image(systemName: "exclamationmark.circle.fill")
                        .foregroundStyle(Color.orange)
                }
            }
            .frame(width: 20)

            Text(T(item.titleKey))
                .font(.system(size: 14))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            if item.status == .running {
                bar(item.progress)
                Text("\(Int(item.progress * 100))%")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                    .frame(width: 38, alignment: .trailing)
            } else if item.status == .done {
                Text(T("setup.done"))
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 11))
        .overlay(
            RoundedRectangle(cornerRadius: 11)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    /// 自己画的细进度条，不用系统的线性 ProgressView（它在 macOS 上会把布局撑乱）
    private func bar(_ progress: Double) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.primary.opacity(0.12))
                Capsule()
                    .fill(Color.accentColor)
                    .frame(width: max(2, geo.size.width * min(max(progress, 0), 1)))
            }
        }
        .frame(width: 110, height: 6)
    }
}
