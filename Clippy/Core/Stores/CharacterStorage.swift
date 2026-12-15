//
//  CharacterStorage.swift
//  Clippy
//
//  Created by Salomé Russier on 16/11/2026.
//

import Foundation

struct CharacterStorage {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> CharacterKind? {
        defaults.string(forKey: Constants.characterKey).flatMap(CharacterKind.init(rawValue:))
    }

    func loadAccessory() -> AccessoryKind? {
        let rawValue: String? = defaults.string(forKey: Constants.accessoryKey)
        if rawValue == Constants.spoonAccessoryRawValue {
            return .custom
        }
        return rawValue.flatMap(AccessoryKind.init(rawValue:))
    }

    func loadStyle() -> CharacterStyle? {
        let rawValue: String? = defaults.string(forKey: Constants.styleKey)
        if rawValue == Constants.cartoonStyleRawValue {
            return .doodle
        }
        return rawValue.flatMap(CharacterStyle.init(rawValue:))
    }

    func save(_ kind: CharacterKind) {
        defaults.set(kind.rawValue, forKey: Constants.characterKey)
    }

    func save(_ accessory: AccessoryKind?) {
        defaults.set(accessory?.rawValue, forKey: Constants.accessoryKey)
    }

    func save(_ style: CharacterStyle) {
        defaults.set(style.rawValue, forKey: Constants.styleKey)
    }
}

private extension Constants {
    static let characterKey: String = "character"
    static let accessoryKey: String = "accessory"
    static let styleKey: String = "style"
    static let cartoonStyleRawValue: String = "cartoon"
    static let spoonAccessoryRawValue: String = "spoon"
}
