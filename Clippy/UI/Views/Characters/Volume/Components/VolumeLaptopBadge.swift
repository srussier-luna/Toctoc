//
//  VolumeLaptopBadge.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeLaptopBadge: View {
    var body: some View {
        VStack(spacing: Constants.hingeGap) {
            VolumeShape(RoundedRectangle(cornerRadius: Constants.lidRadius), material: Constants.aluminium, gloss: Constants.gloss)
                .frame(width: Constants.lidSize.width, height: Constants.lidSize.height)
                .overlay {
                    RoundedRectangle(cornerRadius: Constants.screenRadius)
                        .fill(.linearGradient(colors: Constants.screenColors, startPoint: .topLeading, endPoint: .bottomTrailing))
                        .overlay(alignment: .topLeading) {
                            VStack(alignment: .leading, spacing: Constants.codeSpacing) {
                                ForEach(Constants.codeWidths, id: \.self) { width in
                                    Capsule()
                                        .fill(Constants.codeColor)
                                        .frame(width: width, height: Constants.codeHeight)
                                }
                            }
                            .padding(Constants.codeInset)
                        }
                        .frame(width: Constants.screenSize.width, height: Constants.screenSize.height)
                }
            VolumeShape(Capsule(), material: Constants.aluminium, gloss: Constants.gloss)
                .frame(width: Constants.baseSize.width, height: Constants.baseSize.height)
        }
    }
}

private extension Constants {
    static let aluminium: VolumeMaterial = .init(light: .white, base: .init(white: 0.8), shade: .init(white: 0.5))
    static let gloss: Double = 0.7
    static let screenColors: [Color] = [.init(red: 0.42, green: 0.72, blue: 1), .init(red: 0.16, green: 0.3, blue: 0.7)]
    static let codeColor: Color = .white.opacity(0.85)
    static let codeWidths: [CGFloat] = [6, 4, 5]
    static let codeHeight: CGFloat = 1
    static let codeSpacing: CGFloat = 1
    static let codeInset: CGFloat = 1.5
    static let lidSize: CGSize = .init(width: 15, height: 10.5)
    static let lidRadius: CGFloat = 2
    static let screenSize: CGSize = .init(width: 12.5, height: 8)
    static let screenRadius: CGFloat = 1
    static let baseSize: CGSize = .init(width: 19, height: 3)
    static let hingeGap: CGFloat = -0.5
}
