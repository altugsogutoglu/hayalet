import AppKit
import GhosttyKit

/// Owns the libghostty app and routes its callbacks to terminal views.
final class GhosttyRuntime {
    private(set) var app: ghostty_app_t?
    private var config: ghostty_config_t?

    init?() {
        guard let config = ghostty_config_new() else { return nil }
        // Reuses the user's existing Ghostty config (~/.config/ghostty/config).
        ghostty_config_load_default_files(config)
        ghostty_config_load_recursive_files(config)
        ghostty_config_finalize(config)
        self.config = config

        var runtime = ghostty_runtime_config_s(
            userdata: Unmanaged.passUnretained(self).toOpaque(),
            supports_selection_clipboard: false,
            wakeup_cb: { userdata in GhosttyRuntime.wakeup(userdata) },
            action_cb: { _, target, action in GhosttyRuntime.action(target: target, action: action) },
            read_clipboard_cb: { userdata, location, state, mimes, mimesLen, list in
                GhosttyRuntime.readClipboard(userdata, location: location, state: state, mimes: mimes, mimesLen: mimesLen, list: list)
            },
            confirm_read_clipboard_cb: { userdata, _, state, _ in
                // No confirmation UI yet: deny anything that needs one.
                guard let view = GhosttyRuntime.view(from: userdata), let surface = view.surface else { return }
                ghostty_surface_deny_clipboard_request(surface, state)
            },
            write_clipboard_cb: { _, location, content, len, confirm in
                GhosttyRuntime.writeClipboard(location: location, content: content, len: len, confirm: confirm)
            },
            close_surface_cb: { userdata, _ in
                guard let view = GhosttyRuntime.view(from: userdata) else { return }
                DispatchQueue.main.async { view.window?.close() }
            }
        )

        guard let app = ghostty_app_new(&runtime, config) else {
            ghostty_config_free(config)
            return nil
        }
        self.app = app
    }

    deinit {
        if let app { ghostty_app_free(app) }
        if let config { ghostty_config_free(config) }
    }

    func setFocus(_ focused: Bool) {
        guard let app else { return }
        ghostty_app_set_focus(app, focused)
    }

    private func tick() {
        guard let app else { return }
        ghostty_app_tick(app)
    }

    // MARK: Callbacks

    private static func view(from userdata: UnsafeMutableRawPointer?) -> TerminalView? {
        guard let userdata else { return nil }
        return Unmanaged<TerminalView>.fromOpaque(userdata).takeUnretainedValue()
    }

    private static func wakeup(_ userdata: UnsafeMutableRawPointer?) {
        guard let userdata else { return }
        let runtime = Unmanaged<GhosttyRuntime>.fromOpaque(userdata).takeUnretainedValue()
        DispatchQueue.main.async { runtime.tick() }
    }

    private static func action(target: ghostty_target_s, action: ghostty_action_s) -> Bool {
        switch action.tag {
        case GHOSTTY_ACTION_SET_TITLE:
            guard target.tag == GHOSTTY_TARGET_SURFACE,
                  let surface = target.target.surface,
                  let view = view(from: ghostty_surface_userdata(surface)) else { return false }
            let title = String(cString: action.action.set_title.title)
            DispatchQueue.main.async { view.window?.title = title }
            return true

        case GHOSTTY_ACTION_NEW_WINDOW:
            DispatchQueue.main.async {
                (NSApp.delegate as? AppDelegate)?.newWindow(nil)
            }
            return true

        case GHOSTTY_ACTION_QUIT:
            DispatchQueue.main.async { NSApp.terminate(nil) }
            return true

        default:
            return false
        }
    }

    private static let textTypes: [String: NSPasteboard.PasteboardType] = [
        "text/plain": .string,
        "text/plain;charset=utf-8": .string,
        "text/html": .html,
    ]

    private static func readClipboard(
        _ userdata: UnsafeMutableRawPointer?,
        location: ghostty_clipboard_e,
        state: UnsafeMutableRawPointer,
        mimes: UnsafePointer<UnsafePointer<CChar>>,
        mimesLen: Int,
        list: Bool
    ) -> ghostty_clipboard_read_result_e {
        guard location == GHOSTTY_CLIPBOARD_STANDARD,
              let view = view(from: userdata),
              let surface = view.surface else { return GHOSTTY_CLIPBOARD_READ_UNSUPPORTED }

        let pasteboard = NSPasteboard.general
        var contents: [(mime: String, data: Data)] = []
        for i in 0..<mimesLen {
            let mime = String(cString: mimes[i])
            guard !contents.contains(where: { $0.mime == mime }),
                  let type = textTypes[mime],
                  let string = pasteboard.string(forType: type) else { continue }
            contents.append((mime, Data(string.utf8)))
        }
        if contents.isEmpty && !list { return GHOSTTY_CLIPBOARD_READ_UNAVAILABLE }

        let available: [String] = list && pasteboard.string(forType: .string) != nil ? ["text/plain"] : []

        var allocated: [UnsafeMutablePointer<CChar>] = []
        defer { allocated.forEach { free($0) } }

        var cContents: [ghostty_clipboard_content_s] = []
        for entry in contents {
            guard let mime = strdup(entry.mime),
                  let buf = malloc(max(entry.data.count, 1))?.assumingMemoryBound(to: CChar.self) else { continue }
            allocated.append(mime)
            allocated.append(buf)
            entry.data.copyBytes(to: UnsafeMutableRawBufferPointer(start: buf, count: entry.data.count))
            cContents.append(ghostty_clipboard_content_s(mime: mime, data: buf, len: entry.data.count))
        }
        var cAvailable: [UnsafePointer<CChar>] = []
        for mime in available {
            guard let str = strdup(mime) else { continue }
            allocated.append(str)
            cAvailable.append(UnsafePointer(str))
        }

        cContents.withUnsafeBufferPointer { contentsBuf in
            cAvailable.withUnsafeBufferPointer { availableBuf in
                var complete = ghostty_clipboard_complete_s(
                    contents: contentsBuf.baseAddress,
                    contents_len: contentsBuf.count,
                    available: availableBuf.baseAddress,
                    available_len: availableBuf.count,
                    confirmed: false,
                    remember: false)
                ghostty_surface_complete_clipboard_request(surface, &complete, state)
            }
        }
        return GHOSTTY_CLIPBOARD_READ_STARTED
    }

    private static func writeClipboard(
        location: ghostty_clipboard_e,
        content: UnsafePointer<ghostty_clipboard_content_s>?,
        len: Int,
        confirm: Bool
    ) {
        // Writes that need confirmation (OSC 52 under a restrictive policy) are dropped until there is UI for it.
        guard location == GHOSTTY_CLIPBOARD_STANDARD, !confirm, let content, len > 0 else { return }
        for i in 0..<len {
            let item = content[i]
            guard String(cString: item.mime).hasPrefix("text/plain") else { continue }
            let string = String(decoding: UnsafeRawBufferPointer(start: item.data, count: item.len), as: UTF8.self)
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(string, forType: .string)
            return
        }
    }
}
