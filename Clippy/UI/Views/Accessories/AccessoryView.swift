//
//  AccessoryView.swift
//  Clippy
//
//  Created by Salomé Russier on 16/11/2026.
//

import SwiftUI

struct AccessoryView: View {
    let kind: AccessoryKind
    let character: CharacterKind

    init(_ kind: AccessoryKind, for character: CharacterKind) {
        self.kind = kind
        self.character = character
    }

    var body: some View {
        switch kind {
        case .cap:
            CapAccessory()
        case .glasses:
            GlassesAccessory()
        case .bowTie:
            BowTieAccessory()
        case .headphones:
            HeadphonesAccessory()
        case .beanie:
            BeanieAccessory()
        case .scarf:
            ScarfAccessory()
        case .mustache:
            MustacheAccessory()
        case .flower:
            FlowerAccessory()
        case .custom:
            CustomAccessoryView(character)
        }
    }
}
