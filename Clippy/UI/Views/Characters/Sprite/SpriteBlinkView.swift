//
//  SpriteBlinkView.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct SpriteBlinkView: View {
    let name: SpriteName
    let style: CharacterStyle
    let size: CGSize

    var body: some View {
        SpriteImage(name: name, style: style, size: size)
            .phaseAnimator(Constants.opacities) { view, opacity in
                view.opacity(opacity)
            } animation: { opacity in
                opacity > 0 ? .linear(duration: Constants.switchDuration).delay(Constants.openDelay) : .linear(duration: Constants.switchDuration).delay(Constants.closedDelay)
            }
    }
}

private extension Constants {
    static let opacities: [Double] = [0, 1]
    static let openDelay: Double = 3.6
    static let closedDelay: Double = 0.12
    static let switchDuration: Double = 0.01
}
