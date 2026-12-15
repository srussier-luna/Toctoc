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

    init(blinking kind: CharacterKind, style: CharacterStyle) {
        text = "\(kind.rawValue)-\(style.rawValue)-\(Constants.blinkName)"
    }

    init(_ accessory: AccessoryKind, for character: CharacterKind, style: CharacterStyle) {
        switch accessory {
        case .custom: text = "\(accessory.rawValue)-\(character.rawValue)-\(style.rawValue)"
        default: text = "\(accessory.rawValue)-\(style.rawValue)"
        }
    }

    private static func moodName(_ mood: Mood) -> String {
        switch mood {
        case .idle: "idle"
        case .working: "working"
        case .finished: "finished"
        case .waiting: "waiting"
        case .failed: "failed"
        }
    }
}

private extension Constants {
    static let blinkName: String = "blink"
}
