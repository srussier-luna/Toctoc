//
//  StyleComparisonCell.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct StyleComparisonCell: View {
    let kind: CharacterKind
    let style: CharacterStyle
    let mood: Mood
    let accessory: AccessoryKind?
    let isApplied: Bool

    var body: some View {
        CharacterView(kind, mood: mood)
            .accessory(accessory)
            .style(style)
            .scaleEffect(Constants.zoom)
            .frame(width: Constants.cellSize.width, height: Constants.cellSize.height)
            .background(isApplied ? Constants.appliedColor : .clear, in: .rect(cornerRadius: Constants.cornerRadius))
    }
}

private extension Constants {
    static let zoom: CGFloat = 1.3
    static let cellSize: CGSize = .init(width: 110, height: 160)
    static let cornerRadius: CGFloat = 14
    static let appliedColor: Color = .white.opacity(0.7)
}
