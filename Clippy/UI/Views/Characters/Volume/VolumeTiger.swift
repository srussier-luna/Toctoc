//
//  VolumeTiger.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeTiger: View {
    let mood: Mood

    var body: some View {
        ZStack {
            VolumeContactShadow(width: Constants.shadowWidth)
                .offset(y: Constants.shadowY)
            VolumeTigerTail(material: Constants.fur, stripeColor: Constants.stripeColor, isWagging: mood == .working)
                .offset(x: Constants.tailX, y: Constants.tailY)
            ForEach(Constants.mirrors, id: \.self) { mirror in
                VolumeShape(Circle(), material: Constants.darkFur, gloss: Constants.furGloss)
                    .frame(width: Constants.earSize, height: Constants.earSize)
                    .overlay {
                        Circle()
                            .fill(Constants.innerEarColor)
                            .frame(width: Constants.innerEarSize, height: Constants.innerEarSize)
                    }
                    .scaleEffect(y: mood == .failed ? Constants.droopedEarScale : 1)
                    .offset(
                        x: mirror * (mood == .failed ? Constants.droopedEarX : Constants.earX),
                        y: mood == .failed ? Constants.droopedEarY : Constants.earY
                    )
            }
            VolumeShape(Ellipse(), material: Constants.fur, gloss: Constants.furGloss)
                .frame(width: Constants.bodySize.width, height: Constants.bodySize.height)
                .offset(y: Constants.bodyY)
            VolumeShape(Ellipse(), material: Constants.cream, gloss: Constants.furGloss)
                .frame(width: Constants.bellySize.width, height: Constants.bellySize.height)
                .offset(y: Constants.bellyY)
            ForEach(Constants.mirrors, id: \.self) { mirror in
                ForEach(Constants.bodyStripes, id: \.self) { stripe in
                    stripeView(angle: mirror * stripe.angle)
                        .offset(x: mirror * stripe.offset.width, y: stripe.offset.height)
                }
                VolumeShape(Ellipse(), material: Constants.fur, gloss: Constants.furGloss)
                    .frame(width: Constants.pawSize.width, height: Constants.pawSize.height)
                    .offset(x: mirror * Constants.pawX, y: Constants.pawY)
            }
            VolumeShape(Ellipse(), material: Constants.fur, gloss: Constants.headGloss)
                .frame(width: Constants.headSize.width, height: Constants.headSize.height)
                .offset(y: Constants.headY)
            ForEach(Constants.foreheadStripes, id: \.self) { stripe in
                stripeView(angle: stripe.angle)
                    .offset(stripe.offset)
            }
            ForEach(Constants.mirrors, id: \.self) { mirror in
                ForEach(Constants.cheekStripes, id: \.self) { stripe in
                    stripeView(angle: Constants.cheekTurn + mirror * stripe.angle)
                        .offset(x: mirror * stripe.offset.width, y: stripe.offset.height)
                }
                VolumeBlush()
                    .offset(x: mirror * Constants.blushX, y: Constants.blushY)
            }
            VolumeMuzzle(material: Constants.cream, nose: Constants.nose, whiskerColor: Constants.whiskerColor)
                .offset(y: Constants.muzzleY)
            HappyEyeShape()
                .stroke(Constants.stripeColor, style: .init(lineWidth: Constants.smileWidth, lineCap: .round))
                .frame(width: Constants.smileSize.width, height: Constants.smileSize.height)
                .rotationEffect(.degrees(Constants.smileAngle))
                .offset(y: Constants.smileY)
                .opacity(mood == .finished ? 1 : 0)
            VolumeEyePairView(.tiger, mood: mood)
                .offset(y: Constants.eyesY)
        }
        .frame(width: Constants.size.width, height: Constants.size.height)
    }

    private func stripeView(angle: Double) -> some View {
        Capsule()
            .fill(Constants.stripeColor)
            .frame(width: Constants.stripeSize.width, height: Constants.stripeSize.height)
            .rotationEffect(.degrees(angle))
    }
}

private extension Constants {
    static let size: CGSize = .init(width: 60, height: 72)
    static let mirrors: [CGFloat] = [-1, 1]
    static let fur: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.78, blue: 0.42),
        base: .init(red: 0.97, green: 0.58, blue: 0.18),
        shade: .init(red: 0.78, green: 0.38, blue: 0.08)
    )
    static let darkFur: VolumeMaterial = .init(
        light: .init(red: 0.98, green: 0.66, blue: 0.3),
        base: .init(red: 0.9, green: 0.48, blue: 0.13),
        shade: .init(red: 0.7, green: 0.32, blue: 0.06)
    )
    static let cream: VolumeMaterial = .init(
        light: .white,
        base: .init(red: 0.99, green: 0.95, blue: 0.87),
        shade: .init(red: 0.86, green: 0.76, blue: 0.62)
    )
    static let nose: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.72, blue: 0.74),
        base: .init(red: 0.93, green: 0.48, blue: 0.5),
        shade: .init(red: 0.72, green: 0.3, blue: 0.34)
    )
    static let innerEarColor: Color = .init(red: 0.99, green: 0.9, blue: 0.82)
    static let stripeColor: Color = .init(red: 0.2, green: 0.12, blue: 0.08)
    static let whiskerColor: Color = .init(white: 0.98).opacity(0.9)
    static let furGloss: Double = 0.35
    static let headGloss: Double = 0.45
    static let tailX: CGFloat = 14
    static let tailY: CGFloat = 12
    static let earSize: CGFloat = 13
    static let innerEarSize: CGFloat = 6
    static let earX: CGFloat = 19
    static let earY: CGFloat = -31
    static let droopedEarX: CGFloat = 25
    static let droopedEarY: CGFloat = -22
    static let droopedEarScale: CGFloat = 0.7
    static let headSize: CGSize = .init(width: 54, height: 44)
    static let headY: CGFloat = -13
    static let bodySize: CGSize = .init(width: 44, height: 38)
    static let bodyY: CGFloat = 17
    static let bellySize: CGSize = .init(width: 26, height: 24)
    static let bellyY: CGFloat = 22
    static let stripeSize: CGSize = .init(width: 2.6, height: 7.5)
    static let bodyStripes: [TigerStripe] = [
        .init(offset: .init(width: 17, height: 14), angle: -25),
        .init(offset: .init(width: 18, height: 24), angle: -25)
    ]
    static let foreheadStripes: [TigerStripe] = [
        .init(offset: .init(width: 0, height: -32), angle: 0),
        .init(offset: .init(width: -5, height: -31), angle: -14),
        .init(offset: .init(width: 5, height: -31), angle: 14)
    ]
    static let cheekTurn: Double = 90
    static let cheekStripes: [TigerStripe] = [
        .init(offset: .init(width: 21, height: -17), angle: -12),
        .init(offset: .init(width: 22, height: -11), angle: 0),
        .init(offset: .init(width: 21, height: -5), angle: 12)
    ]
    static let pawSize: CGSize = .init(width: 13, height: 8)
    static let pawX: CGFloat = 10
    static let pawY: CGFloat = 33
    static let blushX: CGFloat = 18
    static let blushY: CGFloat = -5
    static let muzzleY: CGFloat = 0
    static let eyesY: CGFloat = -20
    static let smileSize: CGSize = .init(width: 12, height: 5)
    static let smileWidth: CGFloat = 1.8
    static let smileAngle: Double = 180
    static let smileY: CGFloat = 9
    static let shadowWidth: CGFloat = 46
    static let shadowY: CGFloat = 36
}
