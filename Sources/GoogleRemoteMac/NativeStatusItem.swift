import AppKit
import Combine

@MainActor
final class NativeStatusItem: NSObject {
    private let item: NSStatusItem
    private var visibility: AnyCancellable?

    override init() {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        super.init()
        if let button = item.button {
            button.image = NagaStatusIcon.image()
            button.image?.isTemplate = true
            button.toolTip = "点击打开小娜迦设置"
            button.target = self
            button.action = #selector(openSettings)
        }
        item.isVisible = Preferences.shared.showMenu
        visibility = Preferences.shared.$showMenu.sink { [weak self] visible in
            Task { @MainActor in
                self?.item.isVisible = visible
            }
        }
        DiagnosticLog.record("menubar.native.ready")
    }

    @objc private func openSettings() {
        SettingsWindowPresenter.requestOpen()
    }
}
