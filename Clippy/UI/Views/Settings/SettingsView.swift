//
//  SettingsView.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct SettingsView: View {
    private let store: CharacterStore

    init(store: CharacterStore) {
        self.store = store
    }

    var body: some View {
        TabView {
            Tab("Apparence", systemImage: Constants.appearanceSymbol) {
                AppearanceSettingsView(store: store)
            }
            Tab("Comportement", systemImage: Constants.behaviorSymbol) {
                BehaviorSettingsView()
            }
            Tab("Effets", systemImage: Constants.effectsSymbol) {
                EffectsSettingsView()
            }
        }
        .frame(width: Constants.width)
    }
}

private extension Constants {
    static let appearanceSymbol: String = "paintpalette"
    static let behaviorSymbol: String = "gearshape"
    static let effectsSymbol: String = "sparkles"
    static let width: CGFloat = 480
}
