import SwiftUI
import AppKit

/// The real app icon, reused wherever the app shows its own brand in the UI.
struct NagaBrandIcon: View {
    var size: CGFloat = 40

    var body: some View {
        Image(nsImage: NSApplication.shared.applicationIconImage)
            .resizable()
            .interpolation(.high)
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// The menu-bar template mark: the five waveform bars from the app icon.
enum NagaStatusIcon {
    static func image() -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size)
        for name in ["MenuBarIcon", "MenuBarIcon@2x"] {
            guard let url = Bundle.main.url(forResource: name, withExtension: "png"),
                  let data = try? Data(contentsOf: url),
                  let rep = NSBitmapImageRep(data: data) else { continue }
            rep.size = size
            image.addRepresentation(rep)
        }
        guard !image.representations.isEmpty else {
            guard let fallback = NSImage(systemSymbolName: "waveform", accessibilityDescription: "小娜迦") else {
                return image
            }
            fallback.isTemplate = true
            return fallback
        }
        image.isTemplate = true
        image.accessibilityDescription = "小娜迦"
        return image
    }
}
