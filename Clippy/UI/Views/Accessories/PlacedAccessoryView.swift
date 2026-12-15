//
//  PlacedAccessoryView.swift
//  Clippy
//
//  Created by Salomé Russier on 16/11/2026.
//

import SwiftUI

struct PlacedAccessoryView: View {
    let accessory: AccessoryKind?
    let character: CharacterKind
    let style: CharacterStyle

    init(_ accessory: AccessoryKind?, on character: CharacterKind, style: CharacterStyle) {
        self.accessory = accessory
        self.character = character
        self.style = style
    }

    var body: some View {
        if let accessory {
            let placement: AccessoryPlacement = .init(character: character, accessory: accessory)
            styledAccessory(accessory)
                .scaleEffect(placement.scale)
                .rotationEffect(.degrees(placement.angle))
                .offset(placement.offset)
        }
    }

    @ViewBuilder
    private func styledAccessory(_ accessory: AccessoryKind) -> some View {
        switch style {
        case .original:
            AccessoryView(accessory, for: character)
        case .pixelArt, .doodle:
            SpriteAccessoryView(accessory, for: character, style: style)
        case .threeDimensional:
            VolumeAccessoryView(accessory, for: character)
        }
    }
}
