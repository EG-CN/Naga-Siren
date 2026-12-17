import SwiftUI

struct SettingsSchemesPage: View {
    @ObservedObject var mappings: MappingStore

    var body: some View {
        VStack(spacing: 18) {
            currentSchemeCard
            managementCard
        }
    }

    private var currentSchemeCard: some View {
        SettingsCard(
            title: "当前方案",
            subtitle: "切换方案后会自动保存当前选择",
            icon: "square.stack"
        ) {
            SettingsRow(title: "正在使用") {
                Picker("正在使用", selection: $mappings.selected) {
                    ForEach(mappings.schemes) { scheme in
                        Text(scheme.name).tag(scheme.id)
                    }
                }
                .labelsHidden()
                .frame(width: 280)
                .onChange(of: mappings.selected) { _, _ in
                    mappings.save()
                }
            }

            SettingsRow(title: "方案名称") {
                TextField("方案名称", text: $mappings.schemes[mappings.current].name)
                    .settingsFieldStyle()
                    .frame(width: 280)
            }

            HStack {
                Spacer(minLength: 0)
                Button("保存名称") { mappings.save() }
                    .buttonStyle(WaterPrimaryButtonStyle())
            }
        }
    }

    private var managementCard: some View {
        SettingsCard(
            title: "方案管理",
            subtitle: "新建、复制、删除或导入导出方案",
            icon: "square.on.square"
        ) {
            HStack(spacing: 10) {
                Button("新建空白方案") {
                    let scheme = MappingScheme(
                        name: "新方案",
                        buttons: mappings.ids.map { ButtonMapping(id: $0) }
                    )
                    mappings.schemes.append(scheme)
                    mappings.selected = scheme.id
                    mappings.save()
                }
                Button("复制") { mappings.duplicate() }
                Spacer(minLength: 8)
                Button("删除", role: .destructive) { mappings.remove() }
                    .disabled(mappings.schemes.count < 2)
            }

            SettingsDivider()

            HStack(spacing: 10) {
                Button("导入方案") { mappings.importFile() }
                Button("导出当前方案") { mappings.export() }
                Spacer(minLength: 0)
            }

            SettingsNote("导入的方案会作为新方案追加到列表中，并切换为当前方案。")

            Text(mappings.status)
                .font(.caption)
                .foregroundStyle(QuietWater.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .settingsSecondaryButtonStyle()
    }
}
