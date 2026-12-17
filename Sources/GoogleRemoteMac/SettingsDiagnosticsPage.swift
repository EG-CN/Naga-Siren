import SwiftUI
import Speech
import AVFoundation
import CoreGraphics
@preconcurrency import ApplicationServices

struct SettingsDiagnosticsPage: View {
    @ObservedObject var probe: RemoteProbe
    @ObservedObject var capture: AudioCapture
    let checkToken: Int
    let refresh: () -> Void
    let finishSetup: () -> Void

    init(
        probe: RemoteProbe,
        capture: AudioCapture,
        checkToken: Int,
        refresh: @escaping () -> Void,
        finishSetup: @escaping () -> Void
    ) {
        self.probe = probe
        self.capture = capture
        self.checkToken = checkToken
        self.refresh = refresh
        self.finishSetup = finishSetup
    }

    private var setupRequirementsMet: Bool {
        AXIsProcessTrusted() &&
        AVCaptureDevice.authorizationStatus(for: .audio) == .authorized &&
        CGPreflightListenEventAccess() &&
        (try? DoubaoBridge.device()) != nil
    }

    var body: some View {
        VStack(spacing: 18) {
            checkCard
            DiagnosticLogPanel()
            eventsCard
        }
    }

    private var checkCard: some View {
        SettingsCard(
            title: "设置检查",
            subtitle: "逐项确认小娜迦的运行条件",
            icon: "checkmark.shield"
        ) {
            checkRow(
                "辅助功能",
                ok: AXIsProcessTrusted(),
                hint: "用于触发豆包快捷键和执行映射"
            ) {
                capture.requestInputPermission()
            }
            checkRow(
                "麦克风访问",
                ok: AVCaptureDevice.authorizationStatus(for: .audio) == .authorized,
                hint: "仅手动麦克风测试时采集；电脑语音由豆包负责"
            ) {
                capture.requestMicrophone()
            }
            checkRow(
                "输入监控（按键映射）",
                ok: CGPreflightListenEventAccess(),
                hint: "用于遥控器按键映射；豆包原生语音不依赖小娜迦监听"
            ) {
                capture.requestMonitoring()
            }
            checkRow(
                "Apple 语音识别（备用）",
                ok: SFSpeechRecognizer.authorizationStatus() == .authorized,
                hint: "豆包模式不依赖此权限"
            ) {
                capture.requestSpeech()
            }
            checkRow(
                "遥控器语音",
                ok: probe.voiceReady,
                hint: probe.status
            ) {
                probe.resume()
            }
            checkRow(
                "虚拟音频设备",
                ok: (try? DoubaoBridge.device()) != nil,
                hint: "豆包麦克风须与所选通道对应"
            ) {
                refresh()
            }

            SettingsNote("电脑右 Command / 右 Option 由豆包直接处理，小娜迦不接管电脑语音快捷键。")

            Text(capture.computer.lastSession)
                .font(.caption)
                .foregroundStyle(QuietWater.textSecondary)
                .textSelection(.enabled)

            SettingsDivider()

            HStack(spacing: 10) {
                Button("重新检查") { refresh() }
                Spacer(minLength: 12)
                Button("完成首次设置") {
                    finishSetup()
                }
                .buttonStyle(WaterPrimaryButtonStyle())
                .disabled(!setupRequirementsMet)
            }

            SettingsNote("小娜迦会自动管理豆包麦克风，平时保持内置麦克风。Apple 备用识别权限可稍后开启。")
        }
        .id(checkToken)
        .settingsSecondaryButtonStyle()
    }

    private var eventsCard: some View {
        SettingsCard(
            title: "诊断事件",
            subtitle: "只记录连接和状态，不记录音频或识别全文",
            icon: "list.bullet.rectangle"
        ) {
            let lines = probe.events.suffix(35).joined(separator: "\n")
            Text(lines.isEmpty ? "暂无诊断事件" : lines)
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(lines.isEmpty ? QuietWater.textMuted : QuietWater.textSecondary)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(QuietWater.field, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(QuietWater.hairline, lineWidth: 1)
                }
        }
    }

    private func checkRow(
        _ title: String,
        ok: Bool,
        hint: String,
        action: @escaping () -> Void
    ) -> some View {
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: ok ? "checkmark.circle.fill" : "exclamationmark.circle")
                .foregroundStyle(ok ? QuietWater.seafoam : QuietWater.coral)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.callout)
                    .foregroundStyle(QuietWater.text)
                Text(hint)
                    .font(.caption)
                    .foregroundStyle(QuietWater.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 12)
            if !ok {
                Button("处理", action: action)
            }
        }
        .padding(.vertical, 4)
    }
}
