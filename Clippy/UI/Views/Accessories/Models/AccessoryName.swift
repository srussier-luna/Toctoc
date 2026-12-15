//
//  AccessoryName.swift
//  Clippy
//
//  Created by Salomé Russier on 16/11/2026.
//

struct AccessoryName {
    let text: String

    init(_ kind: AccessoryKind, for character: CharacterKind) {
        let name: String = Self(kind).text
        switch kind {
        case .custom: text = "\(name) (\(CustomAccessoryName(character).text))"
        default: text = name
        }
    }

    init(_ kind: AccessoryKind) {
        switch kind {
        case .cap: text = "Casquette"
        case .glasses: text = "Lunettes"
        case .bowTie: text = "Nœud papillon"
        case .headphones: text = "Casque audio"
        case .beanie: text = "Bonnet"
        case .scarf: text = "Écharpe"
        case .mustache: text = "Moustache"
        case .flower: text = "Fleur"
        case .custom: text = "Personnalisé"
        }
    }
}
