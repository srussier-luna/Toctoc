//
//  StyleMenu.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct StyleMenu: View {
    @Bindable private var store: CharacterStore
    @Environment(\.openWindow) private var openWindow: OpenWindowAction

    init(store: CharacterStore) {
        self.store = store
    }

    var body: some View {
        Menu("Style graphique") {
            Picker("Style graphique", selection: $store.style) {
                ForEach(CharacterStyle.allCases, id: \.self) { style in
                    Text(CharacterStyleName(style).text)
                        .tag(style)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
            .accessibilityIdentifier(Constants.pickerIdentifier)
            Divider()
            Button("Comparer les styles…", action: openComparison)
        }
        .accessibilityIdentifier(Constants.menuIdentifier)
    }

    private func openComparison() {
        openWindow(id: StyleComparisonWindow.id)
        NSApplication.shared.activate()
    }
}

private extension Constants {
    static let menuIdentifier: String = "clippy.styleMenu"
    static let pickerIdentifier: String = "clippy.stylePicker"
}
