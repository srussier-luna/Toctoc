//
//  CharacterMenuView.swift
//  Clippy
//
//  Created by Salomé Russier on 16/11/2026.
//

import SwiftUI

struct CharacterMenuView: View {
    private let store: CharacterStore

    init(store: CharacterStore) {
        self.store = store
    }

    var body: some View {
        CharacterPicker(store: store)
            .pickerStyle(.inline)
        Divider()
        AccessoryMenu(store: store)
        QuitButton()
    }
}
