import SwiftUI

/// Shared surfaces and row primitives for the settings window.
struct SettingsCard<Content: View>: View {
    var title: String = ""
    var subtitle: String? = nil
    var icon: String? = nil
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !title.isEmpty {
                HStack(alignment: .center, spacing: 12) {
                    if let icon {
                        Image(systemName: icon)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(QuietWater.accent)
                            .frame(width: 30, height: 30)
                            .background(QuietWater.accent.opacity(0.14), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.headline)
                            .foregroundStyle(QuietWater.text)
                        if let subtitle {
                            Text(subtitle)
                                .font(.caption)
                                .foregroundStyle(QuietWater.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Spacer(minLength: 0)
                }
            }
            content
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(QuietWater.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(QuietWater.hairline, lineWidth: 1)
        }
    }
}

struct SettingsPageHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(QuietWater.text)
            Text(subtitle)
                .font(.callout)
                .foregroundStyle(QuietWater.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct SettingsToggle: View {
    let title: String
    var detail: String? = nil
    @Binding var isOn: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.callout)
                    .foregroundStyle(QuietWater.text)
                if let detail {
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(QuietWater.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 12)
            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .accessibilityLabel(title)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct SettingsRow<Control: View>: View {
    let title: String
    var detail: String? = nil
    @ViewBuilder var control: Control

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.callout)
                    .foregroundStyle(QuietWater.text)
                if let detail {
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(QuietWater.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 12)
            control
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct SettingsNote: View {
    let text: String
    var icon: String = "info.circle"
    var tint: Color = QuietWater.textMuted

    init(_ text: String, icon: String = "info.circle", tint: Color = QuietWater.textMuted) {
        self.text = text
        self.icon = icon
        self.tint = tint
    }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(tint)
                .frame(width: 14)
            Text(text)
                .font(.caption)
                .foregroundStyle(QuietWater.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct SettingsSubheading: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(QuietWater.textSecondary)
    }
}

struct SettingsDivider: View {
    var body: some View {
        Divider().overlay(QuietWater.hairline)
    }
}

private struct SettingsFieldStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .textFieldStyle(.plain)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(QuietWater.field, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(QuietWater.hairline, lineWidth: 1)
            }
    }
}

extension View {
    func settingsFieldStyle() -> some View {
        modifier(SettingsFieldStyle())
    }

    func settingsSecondaryButtonStyle() -> some View {
        buttonStyle(WaterSecondaryButtonStyle())
    }
}
