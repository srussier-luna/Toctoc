//
//  NSWindowExtension.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import AppKit

extension NSWindow {
    var isSettings: Bool {
        identifier == Constants.settingsIdentifier
    }
}

private extension Constants {
    static let settingsIdentifier: NSUserInterfaceItemIdentifier = .init("com_apple_SwiftUI_Settings_window")
}
