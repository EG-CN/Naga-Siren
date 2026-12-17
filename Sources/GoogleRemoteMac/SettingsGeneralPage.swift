import SwiftUI
import AppKit

struct SettingsGeneralPage: View {
    @ObservedObject private var prefs = Preferences.shared
    @ObservedObject private var startup = LoginStartup.shared

    init() {}

    var body: some View {
        VStack(spacing: 18) {
            menuBarCard
            appearanceCard
            startupCard
        }
        .settingsSecondaryButtonStyle()
    }

    private var menuBarCard: some View {
        SettingsCard(
            title: "菜单栏",
            subtitle: "控制电脑顶部状态栏中的小娜迦图标",
            icon: "menubar.rectangle"
        ) {
            SettingsToggle(
                title: "显示菜单栏图标",
                detail: "关闭后小娜迦仍在后台工作，遥控器语音不受影响",
                isOn: $prefs.showMenu
            )

            if !prefs.showMenu {
                SettingsNote(
                    "菜单栏图标已隐藏。要再次打开设置，请从「应用程序」或聚焦搜索重新启动小娜迦；设置窗口仍打开时也可直接重新开启本开关。",
                    icon: "exclamationmark.triangle.fill",
                    tint: QuietWater.coral
                )
            }

            SettingsDivider()

            HStack(spacing: 12) {
                Text("关闭设置窗口后，小娜迦继续在后台工作。")
                    .font(.caption)
                    .foregroundStyle(QuietWater.textSecondary)
                Spacer(minLength: 12)
                Button("退出小娜迦", role: .destructive) {
                    NSApplication.shared.terminate(nil)
                }
            }
        }
    }

    private var appearanceCard: some View {
        SettingsCard(
            title: "外观与反馈",
            subtitle: "录音时的屏幕提示与提示音",
            icon: "speaker.wave.2"
        ) {
            SettingsToggle(title: "显示录音浮条", isOn: $prefs.showHUD)
            SettingsToggle(title: "开始与结束提示音", isOn: $prefs.sounds)

            SettingsRow(title: "提示音量") {
                HStack(spacing: 10) {
                    Slider(value: $prefs.volume, in: 0...1)
                        .frame(width: 150)
                    Button("试听开始") {
                        Feedback.shared.sound(start: true, preview: true)
                    }
                    Button("试听结束") {
                        Feedback.shared.sound(start: false, preview: true)
                    }
                }
            }

            SettingsNote("提示音从系统播放设备输出；识别通道不混入提示音。使用电脑扬声器时仍可能被实体麦克风拾取，建议使用耳机。")
        }
    }

    private var startupCard: some View {
        SettingsCard(
            title: "日常启动",
            subtitle: "登录 macOS 后自动启动并连接遥控器",
            icon: "power"
        ) {
            SettingsToggle(
                title: "登录后自动启动",
                isOn: Binding(
                    get: { startup.enabled },
                    set: { startup.setEnabled($0) }
                )
            )
            Text(startup.message)
                .font(.caption)
                .foregroundStyle(QuietWater.textSecondary)
            SettingsNote("启动时确认电脑麦克风并自动连接遥控器。")
        }
    }
}
