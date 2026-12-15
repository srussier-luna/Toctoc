//
//  BookAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct BookAccessory: View {
    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .fill(Constants.pagesColor)
                .frame(width: Constants.coverSize.width, height: Constants.coverSize.height - Constants.pagesInset)
                .offset(x: Constants.pagesInset)
            RoundedRectangle(cornerRadius: Constants.cornerRadius)
                .fill(.linearGradient(colors: Constants.coverColors, startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: Constants.coverSize.width, height: Constants.coverSize.height)
                .offset(y: -Constants.pagesInset / 2)
            Rectangle()
                .fill(Constants.spineColor)
                .frame(width: Constants.spineWidth, height: Constants.coverSize.height)
                .offset(y: -Constants.pagesInset / 2)
            Capsule()
                .fill(Constants.labelColor)
                .frame(width: Constants.labelSize.width, height: Constants.labelSize.height)
                .offset(x: Constants.labelX, y: Constants.labelY)
        }
        .frame(width: Constants.coverSize.width + Constants.pagesInset, height: Constants.coverSize.height)
    }
}

private extension Constants {
    static let coverSize: CGSize = .init(width: 30, height: 40)
    static let cornerRadius: CGFloat = 3
    static let pagesInset: CGFloat = 3
    static let coverColors: [Color] = [.init(red: 0.36, green: 0.58, blue: 0.95), .init(red: 0.2, green: 0.38, blue: 0.78)]
    static let pagesColor: Color = .init(red: 0.98, green: 0.96, blue: 0.9)
    static let spineColor: Color = .init(red: 0.16, green: 0.3, blue: 0.64)
    static let spineWidth: CGFloat = 5
    static let labelColor: Color = .init(red: 0.98, green: 0.92, blue: 0.7)
    static let labelSize: CGSize = .init(width: 14, height: 4)
    static let labelX: CGFloat = 10
    static let labelY: CGFloat = -10
}
