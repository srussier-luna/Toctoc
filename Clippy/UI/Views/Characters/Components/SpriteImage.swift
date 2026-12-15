//
//  SpriteImage.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct SpriteImage: View {
    let name: SpriteName
    let style: CharacterStyle
    let size: CGSize

    var body: some View {
        Image(name.text)
            .resizable()
            .interpolation(style == .pixelArt ? .none : .high)
            .frame(width: size.width, height: size.height)
    }
}
