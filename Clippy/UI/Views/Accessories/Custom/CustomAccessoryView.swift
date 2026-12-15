//
//  CustomAccessoryView.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct CustomAccessoryView: View {
    let character: CharacterKind

    init(_ character: CharacterKind) {
        self.character = character
    }

    var body: some View {
        switch character {
        case .paperclip:
            PostItAccessory()
        case .otter:
            StarfishAccessory()
        case .owl:
            BookAccessory()
        case .cup:
            SpoonAccessory()
        case .cloud:
            RainbowAccessory()
        case .plant:
            WateringCanAccessory()
        case .tiger:
            YarnBallAccessory()
        }
    }
}
