//
//  VolumeCustomAccessoryView.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeCustomAccessoryView: View {
    let character: CharacterKind

    init(_ character: CharacterKind) {
        self.character = character
    }

    var body: some View {
        switch character {
        case .paperclip:
            VolumePostItAccessory()
        case .otter:
            VolumeStarfishAccessory()
        case .owl:
            VolumeBookAccessory()
        case .cup:
            VolumeSpoonAccessory()
        case .cloud:
            VolumeRainbowAccessory()
        case .plant:
            VolumeWateringCanAccessory()
        case .tiger:
            VolumeYarnBallAccessory()
        }
    }
}
