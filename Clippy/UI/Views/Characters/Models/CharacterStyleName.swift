//
//  CharacterStyleName.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

struct CharacterStyleName {
    let text: String

    init(_ style: CharacterStyle) {
        switch style {
        case .original: text = "Original"
        case .pixelArt: text = "Pixel art"
        case .doodle: text = "Dessin"
        case .threeDimensional: text = "3D"
        }
    }
}
