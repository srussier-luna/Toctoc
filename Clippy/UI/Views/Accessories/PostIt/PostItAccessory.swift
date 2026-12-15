//
//  PostItAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct PostItAccessory: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .fill(Constants.paperColor)
                .frame(width: Constants.side, height: Constants.side)
                .shadow(color: Constants.shadowColor, radius: Constants.shadowRadius, y: Constants.shadowY)
            Rectangle()
                .fill(Constants.stripColor)
                .frame(width: Constants.side, height: Constants.stripHeight)
                .offset(y: Constants.stripY)
            VStack(alignment: .leading, spacing: Constants.lineSpacing) {
                ForEach(Constants.lineWidths, id: \.self) { width in
                    Capsule()
                        .fill(Constants.lineColor)
                        .frame(width: width, height: Constants.lineHeight)
                }
            }
            .offset(x: Constants.linesX, y: Constants.linesY)
        }
    }
}

private extension Constants {
    static let side: CGFloat = 36
    static let cornerRadius: CGFloat = 2
    static let paperColor: Color = .init(red: 1, green: 0.88, blue: 0.3)
    static let stripColor: Color = .init(red: 0.98, green: 0.8, blue: 0.2)
    static let stripHeight: CGFloat = 7
    static let stripY: CGFloat = -14.5
    static let lineColor: Color = .init(red: 0.55, green: 0.45, blue: 0.2).opacity(0.55)
    static let lineWidths: [CGFloat] = [22, 18, 12]
    static let lineHeight: CGFloat = 2.4
    static let lineSpacing: CGFloat = 4
    static let linesX: CGFloat = -2
    static let linesY: CGFloat = 4
    static let shadowColor: Color = .black.opacity(0.18)
    static let shadowRadius: CGFloat = 1.5
    static let shadowY: CGFloat = 1
}
