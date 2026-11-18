//
//  CharacterPicker.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct CharacterPicker: View {
    @Bindable private var store: CharacterStore

    init(store: CharacterStore) {
        self.store = store
    }

    var body: some View {
        Picker("Personnage", selection: $store.kind) {
            ForEach(CharacterKind.allCases, id: \.self) { kind in
                Text(CharacterName(kind).text)
                    .tag(kind)
            }
        }
        .accessibilityIdentifier(Constants.identifier)
    }
}

private extension Constants {
    static let identifier: String = "clippy.characterPicker"
}
