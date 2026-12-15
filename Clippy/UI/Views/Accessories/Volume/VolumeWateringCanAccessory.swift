//
//  VolumeWateringCanAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeWateringCanAccessory: View {
    var body: some View {
        ZStack {
            Circle()
                .trim(from: Constants.handleTrimStart, to: Constants.handleTrimEnd)
                .stroke(Constants.tin.shade, style: .init(lineWidth: Constants.handleWidth, lineCap: .round))
                .frame(width: Constants.handleDiameter, height: Constants.handleDiameter)
                .offset(x: Constants.handleX, y: Constants.handleY)
            Circle()
                .trim(from: Constants.handleTrimStart, to: Constants.handleTrimEnd)
                .stroke(Constants.tin.light, style: .init(lineWidth: Constants.handleShine, lineCap: .round))
                .frame(width: Constants.handleDiameter, height: Constants.handleDiameter)
                .offset(x: Constants.handleX, y: Constants.handleY - Constants.handleShineLift)
            VolumeShape(Capsule(), material: Constants.tin, gloss: Constants.spoutGloss)
                .frame(width: Constants.spoutSize.width, height: Constants.spoutSize.height)
                .rotationEffect(.degrees(Constants.spoutAngle))
                .offset(x: Constants.spoutX, y: Constants.spoutY)
            VolumeShape(Ellipse(), material: Constants.tin, gloss: Constants.gloss)
                .frame(width: Constants.roseSize.width, height: Constants.roseSize.height)
                .rotationEffect(.degrees(Constants.spoutAngle))
                .offset(x: Constants.roseX, y: Constants.roseY)
            VolumeShape(RoundedRectangle(cornerRadius: Constants.bodyRadius), material: Constants.tin, gloss: Constants.gloss)
                .frame(width: Constants.bodySize.width, height: Constants.bodySize.height)
                .offset(x: Constants.bodyX, y: Constants.bodyY)
            VolumeShape(Ellipse(), material: Constants.opening, gloss: Constants.openingGloss)
                .frame(width: Constants.openingSize.width, height: Constants.openingSize.height)
                .offset(x: Constants.bodyX, y: Constants.openingY)
        }
    }
}

private extension Constants {
    static let tin: VolumeMaterial = .init(
        light: .init(red: 0.7, green: 0.9, blue: 1),
        base: .init(red: 0.36, green: 0.66, blue: 0.9),
        shade: .init(red: 0.18, green: 0.42, blue: 0.7)
    )
    static let opening: VolumeMaterial = .init(
        light: .init(red: 0.3, green: 0.54, blue: 0.78),
        base: .init(red: 0.16, green: 0.36, blue: 0.6),
        shade: .init(red: 0.08, green: 0.22, blue: 0.42)
    )
    static let gloss: Double = 0.6
    static let spoutGloss: Double = 0.4
    static let openingGloss: Double = 0.15
    static let bodySize: CGSize = .init(width: 24, height: 22)
    static let bodyRadius: CGFloat = 5
    static let bodyX: CGFloat = -4
    static let bodyY: CGFloat = 4
    static let openingSize: CGSize = .init(width: 16, height: 4)
    static let openingY: CGFloat = -5
    static let handleDiameter: CGFloat = 18
    static let handleWidth: CGFloat = 3.2
    static let handleShine: CGFloat = 1
    static let handleShineLift: CGFloat = 0.5
    static let handleTrimStart: CGFloat = 0.5
    static let handleTrimEnd: CGFloat = 1
    static let handleX: CGFloat = -4
    static let handleY: CGFloat = -5
    static let spoutSize: CGSize = .init(width: 18, height: 4)
    static let spoutAngle: Double = -35
    static let spoutX: CGFloat = 13
    static let spoutY: CGFloat = -1
    static let roseSize: CGSize = .init(width: 4.5, height: 8.5)
    static let roseX: CGFloat = 20
    static let roseY: CGFloat = -6
}
