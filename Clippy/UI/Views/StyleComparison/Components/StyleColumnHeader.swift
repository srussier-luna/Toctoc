//
//  StyleColumnHeader.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct StyleColumnHeader: View {
    let style: CharacterStyle
    let isApplied: Bool
    let apply: () -> Void

    var body: some View {
        Button(action: apply) {
            Label(CharacterStyleName(style).text, systemImage: isApplied ? Constants.appliedSymbol : Constants.pickSymbol)
                .font(.subheadline.weight(.semibold))
        }
        .buttonStyle(.borderless)
        .help(isApplied ? "Style de Toctoc" : "Appliquer ce style à Toctoc")
    }
}

private extension Constants {
    static let appliedSymbol: String = "checkmark.circle.fill"
    static let pickSymbol: String = "circle"
}
