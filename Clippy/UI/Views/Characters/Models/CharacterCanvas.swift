//
//  CharacterCanvas.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import CoreGraphics

struct CharacterCanvas {
    let size: CGSize
    let accessoryAnchor: CGSize

    init(_ kind: CharacterKind) {
        switch kind {
        case .paperclip: self = Constants.paperclip
        case .otter: self = Constants.otter
        case .owl: self = Constants.owl
        case .cup: self = Constants.cup
        case .cloud: self = Constants.cloud
        case .plant: self = Constants.plant
        case .tiger: self = Constants.tiger
        }
    }

    init(size: CGSize, accessoryAnchor: CGSize = .zero) {
        self.size = size
        self.accessoryAnchor = accessoryAnchor
    }
}

private extension Constants {
    static let paperclip: CharacterCanvas = .init(size: .init(width: 48, height: 110))
    static let otter: CharacterCanvas = .init(size: .init(width: 60, height: 74))
    static let owl: CharacterCanvas = .init(size: .init(width: 60, height: 54))
    static let cup: CharacterCanvas = .init(size: .init(width: 60, height: 58), accessoryAnchor: .init(width: -5, height: 9))
    static let cloud: CharacterCanvas = .init(size: .init(width: 60, height: 64))
    static let plant: CharacterCanvas = .init(size: .init(width: 60, height: 76))
    static let tiger: CharacterCanvas = .init(size: .init(width: 60, height: 72))
}
