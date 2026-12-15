//
//  VolumeEyePairView.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeEyePairView: View {
    let mood: Mood

    var body: some View {
        HStack(spacing: Constants.spacing) {
            VolumeEyeView(style: .init(mood: mood, side: .left))
            VolumeEyeView(style: .init(mood: mood, side: .right))
        }
    }
}

private extension Constants {
    static let spacing: CGFloat = 1
}
