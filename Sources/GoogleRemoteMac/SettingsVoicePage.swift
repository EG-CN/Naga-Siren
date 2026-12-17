import SwiftUI

struct SettingsVoicePage: View {
    @ObservedObject var probe: RemoteProbe
    @ObservedObject var capture: AudioCapture
    @ObservedObject private var prefs = Preferences.shared
    let inputs: [AudioEndpoint]
    let outputs: [AudioEndpoint]
    let refresh: () -> Void

    init(
        probe: RemoteProbe,
        capture: AudioCapture,
        inputs: [AudioEndpoint],
        outputs: [AudioEndpoint],
        refresh: @escaping () -> Void
    ) {
        self.probe = probe
        self.capture = capture
        self.inputs = inputs
        self.outputs = outputs
        self.refresh = refresh
    }

    private var configurationLocked: Bool {
        capture.routeChanging || capture.armed || capture.computer.active || capture.computer.draining || capture.recognizing
    }

    var body: some View {
        VStack(spacing: 18) {
            recognitionCard
            remoteRecordingCard
            sourceCard
            testCard
        }
    }

    private var recognitionCard: some View {
        SettingsCard(
            title: "识别与触发",
            subtitle: "选择识别程序与遥控器触发快捷键",
            icon: "waveform"
        ) {
            SettingsRow(title: "识别程序") {
                Picker("识别程序", selection: $capture.useDoubao) {
                    Text("豆包输入法 · 原生流式输出").tag(true)
                    Text("Apple 本机 · 备用").tag(false)
                }
                .labelsHidden()
                .frame(width: 280)
            }

            SettingsNote("电脑语音直接由豆包控制，右 Command 和右 Option 保持豆包原生行为。下方按住说话快捷键须与豆包一致，用于遥控器触发。")

            SettingsDivider()

            SettingsSubheading("触发快捷键")
            SettingsRow(title: "按住说话") {
                shortcutField($prefs.holdShortcut)
            }
            SettingsRow(title: "开关型语音") {
                shortcutField($prefs.toggleShortcut)
            }
            if prefs.shortcutsConflict {
                SettingsNote(
                    "按住说话与开关型快捷键不能相同",
                    icon: "exclamationmark.triangle.fill",
                    tint: QuietWater.coral
                )
            }
        }
        .disabled(configurationLocked)
    }

    private var remoteRecordingCard: some View {
        SettingsCard(
            title: "遥控器录音",
            subtitle: "选择语音键的触发方式与单次录音上限",
            icon: "mic"
        ) {
            SettingsRow(title: "遥控器模式") {
                Picker("遥控器模式", selection: $prefs.recordingMode) {
                    Text("按住说话，松开结束").tag("hold")
                    Text("按一次开始，再按一次结束").tag("toggle")
                }
                .labelsHidden()
                .frame(width: 280)
            }
            SettingsRow(title: "最长录音") {
                Picker("最长录音", selection: $prefs.maximumSeconds) {
                    ForEach([60, 120, 180, 300, 600], id: \.self) { seconds in
                        Text("\(seconds / 60) 分钟").tag(seconds)
                    }
                }
                .labelsHidden()
                .frame(width: 120)
            }
        }
        .disabled(configurationLocked)
    }

    private var sourceCard: some View {
        SettingsCard(
            title: "自动切换音源",
            subtitle: "只在遥控器录音期间切换豆包的麦克风",
            icon: "arrow.triangle.2.circlepath"
        ) {
            VStack(alignment: .leading, spacing: 10) {
                sourceStep("1", label: "平时", detail: "豆包直接使用内置麦克风")
                sourceStep("2", label: "遥控器录音", detail: "临时切到 MiRemoteV 2ch")
                sourceStep("3", label: "结束、暂停或退出", detail: "恢复内置麦克风")
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(QuietWater.field, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(QuietWater.hairline, lineWidth: 1)
            }

            SettingsRow(title: "电脑麦克风") {
                Picker("电脑麦克风", selection: $prefs.microphoneUID) {
                    Text("自动选择内建麦克风").tag("")
                    ForEach(inputs.filter { $0.name != "MiRemoteV 2ch" }, id: \.uid) { device in
                        Text(device.name).tag(device.uid)
                    }
                }
                .labelsHidden()
                .frame(width: 280)
            }

            SettingsRow(title: "虚拟音频输出") {
                Picker("虚拟音频输出", selection: $prefs.outputUID) {
                    Text("MiRemoteV 2ch（默认）").tag("")
                    ForEach(outputs, id: \.uid) { device in
                        Text(device.name).tag(device.uid)
                    }
                }
                .labelsHidden()
                .frame(width: 280)
            }

            SettingsNote("遥控器开头音频会在切换期间暂存，切换确认后交给豆包。请先结束当前电脑语音，再使用遥控器；两种方式交替使用。请勿选择扬声器输出。")

            Button("刷新音频设备") { refresh() }
                .buttonStyle(WaterSecondaryButtonStyle())
        }
        .disabled(configurationLocked)
    }

    private var testCard: some View {
        SettingsCard(
            title: "测试与试听",
            subtitle: "测试录音只保存在内存中，重新开始或退出后清空",
            icon: "play.circle"
        ) {
            VStack(alignment: .leading, spacing: 10) {
                MicrophoneMeter(computer: capture.computer, capture: capture)
                ComputerRouteStats(computer: capture.computer)
                Text(capture.summary)
                    .font(.caption)
                    .foregroundStyle(QuietWater.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            SettingsDivider()
            SettingsSubheading("电脑麦克风")
            HStack(spacing: 10) {
                Button {
                    if capture.computer.active {
                        capture.computer.stop()
                    } else {
                        capture.computer.start(force: true)
                    }
                } label: {
                    Label(
                        capture.computer.active ? "停止电脑麦克风测试" : "测试电脑麦克风",
                        systemImage: capture.computer.active ? "stop.fill" : "waveform"
                    )
                }
                .disabled(capture.routeChanging || capture.armed || capture.computer.draining || capture.recognizing)

                Button {
                    capture.computer.playPreview()
                } label: {
                    Label("试听电脑麦克风", systemImage: "play.fill")
                }
                .disabled(capture.computer.active || !capture.computer.previewAvailable)
            }
            SettingsNote("测试录音仅在内存保留，最多 30 秒。")

            SettingsDivider()
            SettingsSubheading("遥控器音频")
            HStack(spacing: 10) {
                Button {
                    capture.arm()
                } label: {
                    Label("录一段遥控器声音", systemImage: "record.circle")
                }
                .disabled(
                    capture.routeChanging ||
                    !probe.voiceReady ||
                    capture.armed ||
                    capture.computer.active ||
                    capture.computer.draining ||
                    capture.recognizing
                )

                Button {
                    capture.finish()
                } label: {
                    Label("结束", systemImage: "stop.fill")
                }
                .disabled(!capture.armed)

                Button {
                    capture.play()
                } label: {
                    Label("试听", systemImage: "play.fill")
                }
                .disabled(capture.armed || capture.sampleCount == 0)
            }
            SettingsNote("试听录音仅保存在内存，重新开始或退出后清空。")
        }
        .settingsSecondaryButtonStyle()
    }

    private func shortcutField(_ shortcut: Binding<VoiceShortcut>) -> some View {
        ShortcutRecorder(shortcut: shortcut)
            .frame(width: 230, height: 26)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(QuietWater.field, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(QuietWater.hairline, lineWidth: 1)
            }
    }

    private func sourceStep(_ index: String, label: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(index)
                .font(.caption2.weight(.semibold).monospacedDigit())
                .foregroundStyle(QuietWater.onAccent)
                .frame(width: 18, height: 18)
                .background(QuietWater.accent.opacity(0.75), in: Circle())
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(QuietWater.text)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(QuietWater.textSecondary)
            }
        }
    }
}
