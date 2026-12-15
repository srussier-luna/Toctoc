//
//  SpriteAccessoryView.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct SpriteAccessoryView: View {
    let kind: AccessoryKind
    let character: CharacterKind
    let style: CharacterStyle

    init(_ kind: AccessoryKind, for character: CharacterKind, style: CharacterStyle) {
        self.kind = kind
        self.character = character
        self.style = style
    }

    var body: some View {
        SpriteImage(name: .init(kind, for: character, style: style), style: style, size: Constants.canvasSize)
    }
}

private extension Constants {
    static let canvasSize: CGSize = .init(width: 64, height: 64)
}
