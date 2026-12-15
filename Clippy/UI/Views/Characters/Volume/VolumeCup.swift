//
//  VolumeCup.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeCup<Accessory: View>: View {
    let mood: Mood

    private let accessory: Accessory

    init(mood: Mood, @ViewBuilder accessory: () -> Accessory) {
        self.mood = mood
        self.accessory = accessory()
    }

    var body: some View {
        VStack(spacing: Constants.steamGap) {
            HStack(spacing: Constants.steamSpacing) {
                ForEach(0..<Constants.steamCount, id: \.self) { _ in
                    Capsule()
                        .fill(Constants.steamColor)
                        .frame(width: Constants.steamSize.width, height: Constants.steamSize.height)
                        .blur(radius: Constants.steamBlur)
                }
            }
            .opacity(mood == .working ? 1 : 0)
            ZStack {
                Circle()
                    .stroke(Constants.ceramic.shade, lineWidth: Constants.handleWidth + Constants.handleEdge)
                    .frame(width: Constants.handleSize, height: Constants.handleSize)
                    .offset(x: Constants.handleX, y: Constants.handleY)
                Circle()
                    .stroke(
                        .linearGradient(colors: [Constants.ceramic.light, Constants.ceramic.base], startPoint: .top, endPoint: .bottom),
                        lineWidth: Constants.handleWidth
                    )
                    .frame(width: Constants.handleSize, height: Constants.handleSize)
                    .offset(x: Constants.handleX, y: Constants.handleY)
                VolumeShape(RoundedRectangle(cornerRadius: Constants.cornerRadius), material: Constants.ceramic, gloss: Constants.ceramicGloss)
                    .frame(width: Constants.cupSize.width, height: Constants.cupSize.height)
                VolumeShape(Ellipse(), material: Constants.rim, gloss: Constants.rimGloss)
                    .frame(width: Constants.rimSize.width, height: Constants.rimSize.height)
                    .offset(y: Constants.rimY)
                VolumeShape(Ellipse(), material: mood == .waiting ? Constants.empty : Constants.coffee, gloss: Constants.coffeeGloss)
                    .frame(width: Constants.coffeeSize.width, height: Constants.coffeeSize.height)
                    .offset(y: Constants.coffeeY)
                ForEach(Constants.mirrors, id: \.self) { mirror in
                    VolumeBlush()
                        .offset(x: mirror * Constants.blushX, y: Constants.blushY)
                }
                VolumeEyePairView(.cup, mood: mood)
                    .offset(y: Constants.eyesY)
            }
            .overlay {
                accessory
            }
            .rotationEffect(.degrees(mood == .failed ? Constants.spillAngle : .zero))
            .offset(y: mood == .failed ? Constants.spillLift : .zero)
            .background(alignment: .bottom) {
                ZStack {
                    VolumeContactShadow(width: Constants.shadowWidth)
                        .offset(x: Constants.shadowX, y: Constants.shadowY)
                    VolumeCoffeeSpill()
                        .offset(x: Constants.spillX, y: Constants.spillY)
                        .opacity(mood == .failed ? 1 : 0)
                }
            }
        }
        .offset(x: Constants.shift)
        .frame(width: Constants.size.width, height: Constants.size.height, alignment: .bottom)
    }
}

private extension Constants {
    static let size: CGSize = .init(width: 60, height: 58)
    static let shift: CGFloat = -5
    static let mirrors: [CGFloat] = [-1, 1]
    static let ceramic: VolumeMaterial = .init(
        light: .white,
        base: .init(red: 0.96, green: 0.95, blue: 0.93),
        shade: .init(red: 0.74, green: 0.73, blue: 0.75)
    )
    static let rim: VolumeMaterial = .init(
        light: .white,
        base: .init(red: 0.93, green: 0.92, blue: 0.9),
        shade: .init(red: 0.7, green: 0.69, blue: 0.7)
    )
    static let coffee: VolumeMaterial = .init(
        light: .init(red: 0.62, green: 0.42, blue: 0.27),
        base: .init(red: 0.42, green: 0.26, blue: 0.15),
        shade: .init(red: 0.25, green: 0.14, blue: 0.08)
    )
    static let empty: VolumeMaterial = .init(
        light: .init(red: 0.9, green: 0.89, blue: 0.88),
        base: .init(red: 0.8, green: 0.79, blue: 0.79),
        shade: .init(red: 0.62, green: 0.61, blue: 0.63)
    )
    static let ceramicGloss: Double = 0.85
    static let rimGloss: Double = 0.6
    static let coffeeGloss: Double = 0.45
    static let cupSize: CGSize = .init(width: 44, height: 40)
    static let cornerRadius: CGFloat = 11
    static let rimSize: CGSize = .init(width: 42, height: 10)
    static let rimY: CGFloat = -15
    static let coffeeSize: CGSize = .init(width: 36, height: 7)
    static let coffeeY: CGFloat = -14.5
    static let handleSize: CGFloat = 15
    static let handleWidth: CGFloat = 4
    static let handleEdge: CGFloat = 1.2
    static let handleX: CGFloat = 24
    static let handleY: CGFloat = -2
    static let blushX: CGFloat = 14
    static let blushY: CGFloat = 13
    static let eyesY: CGFloat = 4
    static let steamCount: Int = 3
    static let steamColor: Color = .init(white: 0.85).opacity(0.9)
    static let steamSize: CGSize = .init(width: 3, height: 12)
    static let steamBlur: CGFloat = 0.6
    static let steamSpacing: CGFloat = 5
    static let steamGap: CGFloat = 2
    static let shadowWidth: CGFloat = 50
    static let shadowX: CGFloat = 4
    static let shadowY: CGFloat = 2.5
    static let spillAngle: Double = 25
    static let spillLift: CGFloat = -8
    static let spillX: CGFloat = 24
    static let spillY: CGFloat = 1
}
