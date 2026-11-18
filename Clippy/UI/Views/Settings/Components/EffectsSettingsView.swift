//
//  EffectsSettingsView.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct EffectsSettingsView: View {
    var body: some View {
        Form {
            ForEach(Constants.effects, id: \.self) { effect in
                UpcomingSetting(effect) {
                    Toggle(effect, isOn: .constant(true))
                        .toggleStyle(.checkbox)
                }
            }
        }
        .formStyle(.grouped)
    }
}

private extension Constants {
    static let effects: [String] = [
        "Transpire quand le Mac force",
        "Suit la souris des yeux",
        "Réagit quand on l'embête",
        "Dit bonjour au lancement",
        "Danse à l'appui long",
        "Transitions douces entre humeurs"
    ]
}
