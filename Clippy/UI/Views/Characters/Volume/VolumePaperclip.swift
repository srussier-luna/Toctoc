//
//  VolumePaperclip.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumePaperclip: View {
    let mood: Mood

    var body: some View {
        ZStack(alignment: .top) {
            PaperclipShape()
                .stroke(Constants.edgeColor, style: .init(lineWidth: Constants.edgeWidth, lineCap: .round, lineJoin: .round))
            PaperclipShape()
                .stroke(
                    .linearGradient(colors: Constants.metalColors, startPoint: .topLeading, endPoint: .bottomTrailing),
                    style: .init(lineWidth: Constants.wireWidth, lineCap: .round, lineJoin: .round)
                )
            PaperclipShape()
                .stroke(Constants.shadeColor, style: .init(lineWidth: Constants.shadeWidth, lineCap: .round, lineJoin: .round))
                .offset(Constants.shadeOffset)
                .mask {
                    PaperclipShape()
                        .stroke(style: .init(lineWidth: Constants.wireWidth, lineCap: .round, lineJoin: .round))
                }
            PaperclipShape()
                .stroke(Constants.shineColor, style: .init(lineWidth: Constants.shineWidth, lineCap: .round, lineJoin: .round))
                .offset(Constants.shineOffset)
                .mask {
                    PaperclipShape()
                        .stroke(style: .init(lineWidth: Constants.wireWidth, lineCap: .round, lineJoin: .round))
                }
            VolumeEyePairView(.paperclip, mood: mood)
                .padding(.top, Constants.eyesTop)
                .offset(x: Constants.eyesShift)
        }
        .frame(width: Constants.size.width, height: Constants.size.height)
        .background(alignment: .bottom) {
            VolumeContactShadow(width: Constants.shadowWidth)
                .offset(y: Constants.shadowY)
        }
    }
}

private extension Constants {
    static let size: CGSize = .init(width: 48, height: 110)
    static let edgeColor: Color = .init(white: 0.38)
    static let edgeWidth: CGFloat = 6.4
    static let metalColors: [Color] = [.init(white: 0.97), .init(white: 0.78), .init(white: 0.62), .init(white: 0.84)]
    static let wireWidth: CGFloat = 5.2
    static let shadeColor: Color = .init(white: 0.45).opacity(0.6)
    static let shadeWidth: CGFloat = 2.4
    static let shadeOffset: CGSize = .init(width: 1.2, height: 1.2)
    static let shineColor: Color = .white.opacity(0.95)
    static let shineWidth: CGFloat = 1.3
    static let shineOffset: CGSize = .init(width: -1, height: -1)
    static let eyesTop: CGFloat = 13
    static let eyesShift: CGFloat = 5
    static let shadowWidth: CGFloat = 34
    static let shadowY: CGFloat = -1
}
