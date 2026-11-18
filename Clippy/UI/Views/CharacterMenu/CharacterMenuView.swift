//
//  CharacterMenuView.swift
//  Clippy
//
//  Created by Salomé Russier on 16/11/2026.
//

import SwiftUI

struct CharacterMenuView: View {
    private let store: CharacterStore
    private let settingsWindow: SettingsWindowPresenter

    init(store: CharacterStore, settingsWindow: SettingsWindowPresenter) {
        self.store = store
        self.settingsWindow = settingsWindow
    }

    var body: some View {
        CharacterPicker(store: store)
            .pickerStyle(.inline)
        Divider()
        SettingsButton(settingsWindow: settingsWindow)
        QuitButton()
    }
}
