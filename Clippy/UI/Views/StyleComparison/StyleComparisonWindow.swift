//
//  StyleComparisonWindow.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct StyleComparisonWindow: Scene {
    static let id: String = "styleComparison"

    let store: CharacterStore

    var body: some Scene {
        Window("Styles graphiques", id: Self.id) {
            StyleComparisonView(store: store)
        }
        .windowResizability(.contentMinSize)
    }
}
