//
//  VolumeContactShadow.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeContactShadow: View {
    let width: CGFloat

    var body: some View {
        Ellipse()
            .fill(.black.opacity(Constants.opacity))
            .frame(width: width, height: Constants.height)
            .blur(radius: Constants.blur)
    }
}

private extension Constants {
    static let opacity: Double = 0.28
    static let height: CGFloat = 5
    static let blur: CGFloat = 1.6
}
