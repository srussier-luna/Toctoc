//
//  VolumeEyePairView.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeEyePairView: View {
    let kind: CharacterKind
    let mood: Mood

    init(_ kind: CharacterKind, mood: Mood) {
        self.kind = kind
        self.mood = mood
    }

    var body: some View {
        HStack(spacing: Constants.spacing) {
            VolumeEyeView(expression: .init(kind, mood: mood, side: .left))
            VolumeEyeView(expression: .init(kind, mood: mood, side: .right))
        }
    }
}

private extension Constants {
    static let spacing: CGFloat = 1
}
