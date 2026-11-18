//
//  AppearanceSettingsView.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct AppearanceSettingsView: View {
    @Bindable private var store: CharacterStore

    init(store: CharacterStore) {
        self.store = store
    }

    var body: some View {
        Form {
            Section {
                CharacterPicker(store: store)
                Picker("Accessoire", selection: $store.accessory) {
                    Text("Aucun")
                        .tag(AccessoryKind?.none)
                    ForEach(store.accessories, id: \.self) { accessory in
                        Text(AccessoryName(accessory).text)
                            .tag(AccessoryKind?.some(accessory))
                    }
                }
                .accessibilityIdentifier(Constants.accessoryPickerIdentifier)
            }
            .pickerStyle(.menu)
            Section {
                UpcomingPicker("Style", selection: Constants.style, options: Constants.styles)
                    .pickerStyle(.menu)
                UpcomingPicker("Taille", selection: Constants.size, options: Constants.sizes)
                    .pickerStyle(.segmented)
                UpcomingPicker("Affichage", selection: Constants.display, options: Constants.displays)
                    .pickerStyle(.segmented)
            }
        }
        .formStyle(.grouped)
    }
}

private extension Constants {
    static let accessoryPickerIdentifier: String = "clippy.accessoryPicker"
    static let style: String = "Original"
    static let styles: [String] = ["Original"]
    static let size: String = "Moyen"
    static let sizes: [String] = ["Petit", "Moyen", "Grand"]
    static let display: String = "Personnage"
    static let displays: [String] = ["Personnage", "Encoche"]
}
