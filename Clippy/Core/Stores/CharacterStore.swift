//
//  CharacterStore.swift
//  Clippy
//
//  Created by Salomé Russier on 16/11/2026.
//

import Observation

@MainActor
@Observable
final class CharacterStore {
    var kind: CharacterKind {
        didSet {
            storage.save(kind)
        }
    }
    var accessory: AccessoryKind? {
        didSet {
            storage.save(accessory)
        }
    }
    var style: CharacterStyle {
        didSet {
            storage.save(style)
        }
    }

    @ObservationIgnored private let storage: CharacterStorage

    var accessories: [AccessoryKind] {
        AccessoryKind.allCases
    }

    init(storage: CharacterStorage = .init()) {
        self.storage = storage
        kind = storage.load() ?? Constants.defaultKind
        accessory = storage.loadAccessory()
        style = storage.loadStyle() ?? .original
    }
}

private extension Constants {
    static let defaultKind: CharacterKind = .paperclip
}
