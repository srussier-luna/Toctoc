//
//  SpriteName.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

struct SpriteName {
    let text: String

    init(_ kind: CharacterKind, style: CharacterStyle, mood: Mood) {
        text = "\(kind.rawValue)-\(style.rawValue)-\(Self.moodName(mood))"
    }

    init(_ accessory: AccessoryKind, style: CharacterStyle) {
        text = "\(accessory.rawValue)-\(style.rawValue)"
    }

    private static func moodName(_ mood: Mood) -> String {
        switch mood {
        case .idle, .working, .finished, .waiting, .failed: "idle"
        }
    }
}
