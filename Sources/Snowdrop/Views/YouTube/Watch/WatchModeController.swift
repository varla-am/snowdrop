import AppKit
import SwiftUI

@MainActor
final class WatchModeController: NSObject, NSWindowDelegate {
    static let shared = WatchModeController()

    private var window: NSWindow?

    private override init() {
        super.init()
    }

    var isActive: Bool {
        self.window != nil
    }

    func enter(
        authService: AuthService,
        webKitManager: WebKitManager,
        client: any YouTubeClientProtocol,
        pauseOthers: () -> Void
    ) {
        if let window {
            window.makeKeyAndOrderFront(nil)
            return
        }
        pauseOthers()
        let root = WatchRootView(client: client, webKitManager: webKitManager, close: { [weak self] in self?.exit() })
            .environment(authService)
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 1280, height: 760),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.title = "Snowdrop Watch"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isReleasedWhenClosed = false
        window.backgroundColor = .black
        window.collectionBehavior.insert(.fullScreenPrimary)
        window.contentMinSize = NSSize(width: 720, height: 420)
        window.delegate = self
        window.contentView = NSHostingView(rootView: root)
        window.center()
        self.window = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        window.toggleFullScreen(nil)
    }

    func exit() {
        self.window?.close()
    }

    func windowWillClose(_: Notification) {
        self.window?.contentView = nil
        self.window?.delegate = nil
        self.window = nil
    }
}
