//
//  CustomAccessoryName.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

struct CustomAccessoryName {
    let text: String

    init(_ character: CharacterKind) {
        switch character {
        case .paperclip: text = "Post-it"
        case .otter: text = "Étoile de mer"
        case .owl: text = "Livre"
        case .cup: text = "Cuillère"
        case .cloud: text = "Arc-en-ciel"
        case .plant: text = "Arrosoir"
        case .tiger: text = "Pelote de laine"
        }
    }
}
