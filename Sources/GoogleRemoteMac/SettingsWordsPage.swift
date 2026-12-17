import SwiftUI
import AppKit

struct SettingsWordsPage: View {
    @ObservedObject var capture: AudioCapture
    @ObservedObject private var prefs = Preferences.shared

    init(capture: AudioCapture) {
        self.capture = capture
    }

    var body: some View {
        VStack(spacing: 18) {
            wordsCard
            transcriptCard
        }
        .settingsSecondaryButtonStyle()
    }

    private var wordsCard: some View {
        SettingsCard(
            title: "词表",
            subtitle: "每行一个词，用于 Apple 本机备用识别",
            icon: "text.book.closed"
        ) {
            TextEditor(text: $prefs.commonWords)
                .font(.body)
                .foregroundStyle(QuietWater.text)
                .scrollContentBackground(.hidden)
                .padding(8)
                .frame(height: 260)
                .background(QuietWater.field, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(QuietWater.hairline, lineWidth: 1)
                }

            SettingsNote("豆包的词库仍在豆包内管理，不会偷偷修改其私有数据。")

            HStack(spacing: 10) {
                Button("导入词表") { importWords() }
                Button("导出词表") { exportWords() }
                Spacer(minLength: 0)
            }
        }
    }

    private var transcriptCard: some View {
        SettingsCard(
            title: "最近一次 Apple 识别",
            subtitle: "仅保存在内存中，退出后清空",
            icon: "text.append"
        ) {
            Group {
                if capture.transcript.isEmpty {
                    Text("还没有本机识别结果")
                        .font(.callout)
                        .foregroundStyle(QuietWater.textMuted)
                } else {
                    Text(capture.transcript)
                        .font(.body)
                        .foregroundStyle(QuietWater.text)
                        .textSelection(.enabled)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .topLeading)
            .padding(12)
            .background(QuietWater.field, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(QuietWater.hairline, lineWidth: 1)
            }

            HStack {
                Spacer(minLength: 0)
                Button("清空最近识别") {
                    capture.transcript = ""
                }
            }
        }
    }

    private func importWords() {
        let panel = NSOpenPanel()
        if panel.runModal() == .OK,
           let url = panel.url,
           let text = try? String(contentsOf: url, encoding: .utf8),
           text.utf8.count < 100000 {
            prefs.commonWords = text
        }
    }

    private func exportWords() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "小娜迦-常用词.txt"
        if panel.runModal() == .OK, let url = panel.url {
            try? prefs.commonWords.write(to: url, atomically: true, encoding: .utf8)
        }
    }
}
