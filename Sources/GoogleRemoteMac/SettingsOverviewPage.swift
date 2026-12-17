import SwiftUI

struct SettingsOverviewPage: View {
    @ObservedObject var probe: RemoteProbe
    @ObservedObject var capture: AudioCapture
    let openDiagnostics: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            voiceCard
            connectionCard
        }
        .settingsSecondaryButtonStyle()
    }

    private var voiceCard: some View {
        SettingsCard(
            title: "语音控制",
            subtitle: "遥控器录音时自动切换麦克风，电脑语音仍由豆包原生处理",
            icon: "waveform"
        ) {
            HStack(alignment: .center, spacing: 16) {
                ZStack {
                    Circle()
                        .fill(QuietWater.accent.opacity(0.14))
                        .frame(width: 64, height: 64)
                    Image(systemName: capture.armed || capture.computer.active ? "waveform.circle.fill" : "mic.circle")
                        .font(.system(size: 30, weight: .medium))
                        .foregroundStyle(QuietWater.accent)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(capture.computer.active ? "电脑麦克风" : capture.sourceName)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(QuietWater.text)
                    Text(capture.status)
                        .font(.callout)
                        .foregroundStyle(QuietWater.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }

            SettingsToggle(
                title: "启用自动语音输入",
                isOn: Binding(
                    get: { capture.routeControl.wantsEnabled },
                    set: { capture.enableAutomatic($0) }
                )
            )
            .disabled(capture.routeChanging)

            HStack(spacing: 8) {
                if capture.routeChanging {
                    ProgressView().controlSize(.small)
                }
                Text(capture.routeStatus)
                    .font(.caption)
                    .foregroundStyle(QuietWater.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 10) {
                Button(capture.routeControl.wantsEnabled ? "暂停语音" : "恢复语音") {
                    capture.enableAutomatic(!capture.routeControl.wantsEnabled)
                }
                .disabled(capture.routeChanging)
                .buttonStyle(WaterPrimaryButtonStyle())

                Button("紧急停止") {
                    capture.emergencyStop()
                }
                .buttonStyle(WaterDestructiveButtonStyle())

                Spacer(minLength: 8)

                Button("检查设置", action: openDiagnostics)
            }
        }
    }

    private var connectionCard: some View {
        SettingsCard(
            title: "遥控器连接",
            subtitle: "自动记住并连接上一次使用的遥控器",
            icon: "appletvremote.gen4"
        ) {
            HStack(alignment: .top, spacing: 8) {
                Circle()
                    .fill(probe.connected ? QuietWater.seafoam : QuietWater.coral)
                    .frame(width: 7, height: 7)
                    .padding(.top, 5)
                Text(probe.status)
                    .font(.callout)
                    .foregroundStyle(QuietWater.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }

            HStack(spacing: 10) {
                Button("连接上次遥控器") { probe.resume() }
                Button("扫描设备") { probe.scan() }
                    .disabled(probe.connected)
                Button("断开") { probe.stop() }
                Spacer(minLength: 0)
            }

            if !probe.devices.isEmpty {
                SettingsDivider()
                VStack(spacing: 8) {
                    ForEach(probe.devices, id: \.identifier) { device in
                        HStack(spacing: 10) {
                            Label(device.name ?? "Chromecast Remote", systemImage: "appletvremote.gen4")
                                .font(.callout)
                                .foregroundStyle(QuietWater.text)
                            Spacer(minLength: 12)
                            Button(probe.connected ? "已连接" : "连接") {
                                probe.connect(device)
                            }
                            .disabled(probe.connected)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(QuietWater.field, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(QuietWater.hairline, lineWidth: 1)
                        }
                    }
                }
            }
        }
    }
}
