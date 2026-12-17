import SwiftUI

enum SettingsPage: String, CaseIterable, Identifiable {
    case overview
    case voice
    case remoteButtons
    case schemes
    case words
    case general
    case diagnostics

    var id: String { rawValue }

    var title: String {
        switch self {
        case .overview: return "概览"
        case .voice: return "语音与音频"
        case .remoteButtons: return "遥控器按键"
        case .schemes: return "映射方案"
        case .words: return "常用词"
        case .general: return "通用"
        case .diagnostics: return "检查与诊断"
        }
    }

    var subtitle: String {
        switch self {
        case .overview: return "你的声音，由你掌控"
        case .voice: return "电脑麦克风与遥控器，自动选源"
        case .remoteButtons: return "单击、双击与长按"
        case .schemes: return "为不同场景保存一套操作"
        case .words: return "让本机备用识别更懂你的表达"
        case .general: return "菜单栏、登录启动、外观与提示音"
        case .diagnostics: return "检查权限、连接与音频通道"
        }
    }

    var icon: String {
        switch self {
        case .overview: return "waveform"
        case .voice: return "mic"
        case .remoteButtons: return "appletvremote.gen4"
        case .schemes: return "square.stack"
        case .words: return "text.book.closed"
        case .general: return "slider.horizontal.3"
        case .diagnostics: return "checkmark.shield"
        }
    }
}

struct NagaSettingsView: View {
    @ObservedObject var probe: RemoteProbe
    @ObservedObject var capture: AudioCapture
    @State private var page: SettingsPage = .overview
    @State private var inputs: [AudioEndpoint] = []
    @State private var outputs: [AudioEndpoint] = []
    @State private var checkToken = 0
    @ObservedObject private var mappings: MappingStore

    init(probe: RemoteProbe, capture: AudioCapture) {
        self.probe = probe
        self.capture = capture
        self.mappings = probe.mappings
    }

    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            detail
        }
        .tint(QuietWater.accent)
        .frame(minWidth: 1120, minHeight: 740)
        .background { WindowGlass().ignoresSafeArea() }
        .modifier(TransparentWindowContent())
        .toolbarBackground(.hidden, for: .windowToolbar)
        .task {
            refresh()
            if !UserDefaults.standard.bool(forKey: "naga.setupCompleted") {
                page = .diagnostics
            }
        }
    }

    private var sidebar: some View {
        VStack(spacing: 0) {
            brandHeader
            List(selection: $page) {
                Section("使用") {
                    sidebarRow(.overview)
                    sidebarRow(.voice)
                }
                Section("遥控器") {
                    sidebarRow(.remoteButtons)
                    sidebarRow(.schemes)
                }
                Section("其他") {
                    sidebarRow(.words)
                    sidebarRow(.general)
                }
                Section("支持") {
                    sidebarRow(.diagnostics)
                }
            }
            .listStyle(.sidebar)
            .scrollContentBackground(.hidden)
            SettingsDivider()
            sidebarFooter
        }
        .background(QuietWater.sidebar)
        .navigationSplitViewColumnWidth(min: 200, ideal: 220, max: 260)
    }

    private var brandHeader: some View {
        HStack(spacing: 12) {
            Image(systemName: "water.waves")
                .font(.system(size: 21, weight: .semibold))
                .foregroundStyle(QuietWater.accent)
                .frame(width: 40, height: 40)
                .background(QuietWater.accent.opacity(0.14), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
            VStack(alignment: .leading, spacing: 1) {
                Text("小娜迦")
                    .font(.title3.bold())
                    .foregroundStyle(QuietWater.text)
                Text("Naga Siren")
                    .font(.caption)
                    .foregroundStyle(QuietWater.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.top, 20)
        .padding(.bottom, 18)
    }

    private func sidebarRow(_ item: SettingsPage) -> some View {
        Label(item.title, systemImage: item.icon)
            .foregroundStyle(QuietWater.text)
            .tag(item)
    }

    private var sidebarFooter: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Circle()
                    .fill(probe.voiceReady ? QuietWater.seafoam : QuietWater.coral)
                    .frame(width: 7, height: 7)
                Text(probe.voiceReady ? "遥控器已就绪" : "等待遥控器")
                    .font(.caption)
                    .foregroundStyle(QuietWater.text)
            }
            Label("本机 · Chromecast", systemImage: "laptopcomputer")
                .font(.caption)
                .foregroundStyle(QuietWater.textMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private var detail: some View {
        Group {
            if page == .remoteButtons {
                VStack(alignment: .leading, spacing: 20) {
                    SettingsPageHeader(title: page.title, subtitle: page.subtitle)
                    RemoteButtonPage(store: mappings, capture: capture, receiver: probe.buttons)
                }
                .padding(26)
                .frame(maxWidth: 1200, maxHeight: .infinity, alignment: .topLeading)
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    SettingsPageHeader(title: page.title, subtitle: page.subtitle)
                    ScrollView {
                        content
                            .padding(.bottom, 30)
                            .frame(maxWidth: 960, alignment: .leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .id(page)
                }
                .padding(.horizontal, 30)
                .padding(.top, 24)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(QuietWater.background)
    }

    @ViewBuilder
    private var content: some View {
        switch page {
        case .overview:
            SettingsOverviewPage(probe: probe, capture: capture, openDiagnostics: { page = .diagnostics })
        case .voice:
            SettingsVoicePage(probe: probe, capture: capture, inputs: inputs, outputs: outputs, refresh: refresh)
        case .remoteButtons:
            EmptyView()
        case .schemes:
            SettingsSchemesPage(mappings: mappings)
        case .words:
            SettingsWordsPage(capture: capture)
        case .general:
            SettingsGeneralPage()
        case .diagnostics:
            SettingsDiagnosticsPage(
                probe: probe,
                capture: capture,
                checkToken: checkToken,
                refresh: refresh,
                finishSetup: {
                    UserDefaults.standard.set(true, forKey: "naga.setupCompleted")
                    page = .overview
                }
            )
        }
    }

    private func refresh() {
        inputs = AudioCatalog.devices(input: true)
        outputs = AudioCatalog.devices(input: false)
        LoginStartup.shared.refresh()
        checkToken += 1
    }
}

struct MicrophoneMeter: View {
    @ObservedObject var computer: ComputerVoice
    @ObservedObject var capture: AudioCapture

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "waveform")
                .foregroundStyle(QuietWater.accent)
            ProgressView(value: Double(computer.active ? computer.level : capture.level))
                .tint(QuietWater.accent)
            Text(computer.active ? "电脑" : "遥控器")
                .font(.caption)
                .foregroundStyle(QuietWater.textSecondary)
                .frame(width: 44, alignment: .trailing)
        }
    }
}

struct ComputerRouteStats: View {
    @ObservedObject var computer: ComputerVoice

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("电脑采集：\(computer.inputFrames) 样本 · 已转发：\(computer.forwardedFrames) 样本")
                .font(.caption.monospacedDigit())
                .foregroundStyle(QuietWater.textSecondary)
            if !computer.routeError.isEmpty {
                Text(computer.routeError)
                    .font(.caption)
                    .foregroundStyle(QuietWater.coral)
            }
        }
    }
}
