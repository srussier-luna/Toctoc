//
//  AppearanceSettingsView.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct AppearanceSettingsView: View {
    @Bindable private var store: CharacterStore
    @Environment(\.openWindow) private var openWindow: OpenWindowAction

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
                        Text(AccessoryName(accessory, for: store.kind).text)
                            .tag(AccessoryKind?.some(accessory))
                    }
                }
                .accessibilityIdentifier(Constants.accessoryPickerIdentifier)
            }
            .pickerStyle(.menu)
            Section {
                Picker("Style", selection: $store.style) {
                    ForEach(CharacterStyle.allCases, id: \.self) { style in
                        Text(CharacterStyleName(style).text)
                            .tag(style)
                    }
                }
                .pickerStyle(.menu)
                .accessibilityIdentifier(Constants.stylePickerIdentifier)
                Button("Comparer les styles…", action: openComparison)
                    .accessibilityIdentifier(Constants.compareStylesIdentifier)
                UpcomingPicker("Taille", selection: Constants.size, options: Constants.sizes)
                    .pickerStyle(.segmented)
                UpcomingPicker("Affichage", selection: Constants.display, options: Constants.displays)
                    .pickerStyle(.segmented)
            }
        }
        .formStyle(.grouped)
    }

    private func openComparison() {
        openWindow(id: StyleComparisonWindow.id)
        NSApplication.shared.activate()
    }
}

private extension Constants {
    static let accessoryPickerIdentifier: String = "clippy.accessoryPicker"
    static let stylePickerIdentifier: String = "clippy.stylePicker"
    static let compareStylesIdentifier: String = "clippy.compareStyles"
    static let size: String = "Moyen"
    static let sizes: [String] = ["Petit", "Moyen", "Grand"]
    static let display: String = "Personnage"
    static let displays: [String] = ["Personnage", "Encoche"]
}
