//
//  SettingsButton.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct SettingsButton: View {
    private let settingsWindow: SettingsWindowPresenter

    @Environment(\.openSettings) private var openSettings: OpenSettingsAction

    init(settingsWindow: SettingsWindowPresenter) {
        self.settingsWindow = settingsWindow
    }

    var body: some View {
        Button("Réglages…") {
            settingsWindow.present {
                openSettings()
            }
        }
        .keyboardShortcut(Constants.shortcut)
        .accessibilityIdentifier(Constants.identifier)
    }
}

private extension Constants {
    static let shortcut: KeyEquivalent = ","
    static let identifier: String = "clippy.settings"
}
