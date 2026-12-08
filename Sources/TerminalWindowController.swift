import AppKit

final class TerminalWindowController: NSWindowController, NSWindowDelegate {
    var onClose: (() -> Void)?
    private let terminal: TerminalView

    init(runtime: GhosttyRuntime) {
        terminal = TerminalView(runtime: runtime)
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 900, height: 560),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false)
        window.title = "hayalet"
        window.contentView = terminal
        window.center()
        window.setFrameAutosaveName("hayalet.main")
        window.isReleasedWhenClosed = false
        super.init(window: window)
        window.delegate = self
        window.makeFirstResponder(terminal)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    func windowWillClose(_ notification: Notification) {
        terminal.destroySurface()
        onClose?()
    }
}
