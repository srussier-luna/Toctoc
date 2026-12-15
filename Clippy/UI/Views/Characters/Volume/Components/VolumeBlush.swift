//
//  VolumeBlush.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeBlush: View {
    var body: some View {
        Ellipse()
            .fill(Constants.color)
            .frame(width: Constants.size.width, height: Constants.size.height)
            .blur(radius: Constants.blur)
    }
}

private extension Constants {
    static let color: Color = .init(red: 1, green: 0.45, blue: 0.5).opacity(0.5)
    static let size: CGSize = .init(width: 9, height: 5)
    static let blur: CGFloat = 1.2
}
