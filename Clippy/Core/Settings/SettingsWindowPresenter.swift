//
//  SettingsWindowPresenter.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import AppKit
import OSLog

@MainActor
struct SettingsWindowPresenter {
    private var window: NSWindow? {
        NSApplication.shared.windows.first(where: \.isSettings)
    }

    func present(opening open: () -> Void) {
        let spaceChanges: NotificationCenter.Notifications = NSWorkspace.shared.notificationCenter.notifications(
            named: NSWorkspace.activeSpaceDidChangeNotification
        )
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate()
        open()
        Task {
            guard let window else {
                Constants.logger.error("Settings window not found")
                return
            }
            bringToFront(window)
            let arrival: Task<Void, Never> = Task {
                for await _ in spaceChanges.prefix(1) where window.isVisible {
                    NSApplication.shared.activate()
                    bringToFront(window)
                }
            }
            try? await Task.sleep(for: Constants.spaceSwitchTimeout)
            arrival.cancel()
        }
    }

    func hideFromDockOnClose() async {
        for await notification in NotificationCenter.default.notifications(named: NSWindow.willCloseNotification) {
            guard let window = notification.object as? NSWindow, window.isSettings else {
                continue
            }
            NSApplication.shared.setActivationPolicy(.accessory)
        }
    }

    private func bringToFront(_ window: NSWindow) {
        window.orderFrontRegardless()
        window.makeKeyAndOrderFront(nil)
    }
}

private extension Constants {
    static let logger: Logger = .init(subsystem: "com.srussier.Clippy", category: "settings")
    static let spaceSwitchTimeout: Duration = .milliseconds(1500)
}
