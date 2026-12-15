//
//  VolumeEyeView.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeEyeView: View {
    let expression: VolumeEyeExpression

    var body: some View {
        VStack(spacing: Constants.browSpacing) {
            Capsule()
                .fill(Constants.inkColor)
                .frame(width: Constants.browSize.width, height: Constants.browSize.height)
                .rotationEffect(.degrees(style.browAngle))
                .offset(y: style.browLift)
                .opacity(style.showsBrow ? 1 : 0)
            if style.isHappy {
                HappyEyeShape()
                    .stroke(Constants.inkColor, style: .init(lineWidth: Constants.happyLineWidth, lineCap: .round))
                    .frame(width: Constants.eyeSize.width, height: Constants.happyHeight)
                    .frame(height: Constants.eyeSize.height)
            } else {
                ZStack {
                    Ellipse()
                        .fill(
                            EllipticalGradient(
                                colors: [.white, Constants.scleraShade],
                                center: Constants.scleraLight,
                                startRadiusFraction: Constants.scleraStart,
                                endRadiusFraction: Constants.scleraEnd
                            )
                        )
                    pupil
                        .offset(style.pupilOffset)
                        .modifier(LookAroundModifier(isActive: style.looksAround))
                    if expression.lid > .zero {
                        eyelid
                    }
                }
                .clipShape(.ellipse)
                .overlay {
                    Ellipse()
                        .strokeBorder(Constants.inkColor, lineWidth: Constants.outlineWidth)
                }
                .frame(width: Constants.eyeSize.width, height: Constants.eyeSize.height)
                .modifier(BlinkModifier())
            }
        }
    }

    private var style: EyeStyle {
        expression.style
    }

    private var eyelid: some View {
        Rectangle()
            .fill(.linearGradient(colors: [expression.lidColor, expression.lidColor.mix(with: Constants.inkColor, by: Constants.lidShade)], startPoint: .top, endPoint: .bottom))
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Constants.inkColor)
                    .frame(height: Constants.lidLineWidth)
            }
            .frame(height: Constants.eyeSize.height * expression.lid)
            .frame(maxHeight: .infinity, alignment: .top)
    }

    private var pupil: some View {
        ZStack {
            Circle()
                .fill(
                    EllipticalGradient(
                        colors: [Constants.pupilGlow, Constants.inkColor],
                        center: Constants.pupilGlowCenter,
                        startRadiusFraction: .zero,
                        endRadiusFraction: Constants.pupilGlowReach
                    )
                )
            Circle()
                .fill(.white)
                .frame(width: Constants.mainSparkle, height: Constants.mainSparkle)
                .offset(Constants.mainSparkleOffset)
            Circle()
                .fill(.white.opacity(Constants.smallSparkleOpacity))
                .frame(width: Constants.smallSparkle, height: Constants.smallSparkle)
                .offset(Constants.smallSparkleOffset)
        }
        .frame(width: Constants.pupilSize, height: Constants.pupilSize)
    }
}

private extension Constants {
    static let inkColor: Color = .init(red: 0.12, green: 0.09, blue: 0.08)
    static let pupilGlow: Color = .init(red: 0.33, green: 0.24, blue: 0.2)
    static let scleraShade: Color = .init(red: 0.84, green: 0.86, blue: 0.9)
    static let scleraLight: UnitPoint = .init(x: 0.4, y: 0.32)
    static let scleraStart: CGFloat = 0.25
    static let scleraEnd: CGFloat = 0.8
    static let browSpacing: CGFloat = 1
    static let browSize: CGSize = .init(width: 11, height: 2.5)
    static let eyeSize: CGSize = .init(width: 15, height: 17)
    static let happyHeight: CGFloat = 6
    static let happyLineWidth: CGFloat = 2.6
    static let outlineWidth: CGFloat = 1.4
    static let pupilSize: CGFloat = 8.5
    static let pupilGlowCenter: UnitPoint = .init(x: 0.5, y: 0.75)
    static let pupilGlowReach: CGFloat = 0.6
    static let mainSparkle: CGFloat = 3.2
    static let mainSparkleOffset: CGSize = .init(width: 1.6, height: -1.7)
    static let smallSparkle: CGFloat = 1.5
    static let smallSparkleOffset: CGSize = .init(width: -1.7, height: 1.9)
    static let smallSparkleOpacity: Double = 0.85
    static let lidShade: Double = 0.18
    static let lidLineWidth: CGFloat = 1.4
}
