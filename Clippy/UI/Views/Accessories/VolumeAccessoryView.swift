//
//  VolumeAccessoryView.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeAccessoryView: View {
    let kind: AccessoryKind
    let character: CharacterKind

    init(_ kind: AccessoryKind, for character: CharacterKind) {
        self.kind = kind
        self.character = character
    }

    var body: some View {
        switch kind {
        case .cap:
            VolumeCapAccessory()
        case .glasses:
            VolumeGlassesAccessory()
        case .bowTie:
            VolumeBowTieAccessory()
        case .headphones:
            VolumeHeadphonesAccessory()
        case .beanie:
            VolumeBeanieAccessory()
        case .scarf:
            VolumeScarfAccessory()
        case .mustache:
            VolumeMustacheAccessory()
        case .flower:
            VolumeFlowerAccessory()
        case .custom:
            VolumeCustomAccessoryView(character)
        }
    }
}
