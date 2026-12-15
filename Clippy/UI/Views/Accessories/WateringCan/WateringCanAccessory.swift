//
//  WateringCanAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct WateringCanAccessory: View {
    var body: some View {
        ZStack {
            Circle()
                .trim(from: Constants.handleTrimStart, to: Constants.handleTrimEnd)
                .stroke(Constants.darkColor, style: .init(lineWidth: Constants.handleWidth, lineCap: .round))
                .frame(width: Constants.handleDiameter, height: Constants.handleDiameter)
                .offset(x: Constants.handleX, y: Constants.handleY)
            Capsule()
                .fill(Constants.darkColor)
                .frame(width: Constants.spoutSize.width, height: Constants.spoutSize.height)
                .rotationEffect(.degrees(Constants.spoutAngle))
                .offset(x: Constants.spoutX, y: Constants.spoutY)
            Ellipse()
                .fill(Constants.darkColor)
                .frame(width: Constants.roseSize.width, height: Constants.roseSize.height)
                .rotationEffect(.degrees(Constants.spoutAngle))
                .offset(x: Constants.roseX, y: Constants.roseY)
            RoundedRectangle(cornerRadius: Constants.bodyRadius)
                .fill(.linearGradient(colors: Constants.bodyColors, startPoint: .top, endPoint: .bottom))
                .frame(width: Constants.bodySize.width, height: Constants.bodySize.height)
                .offset(x: Constants.bodyX, y: Constants.bodyY)
            Capsule()
                .fill(Constants.highlightColor)
                .frame(width: Constants.highlightSize.width, height: Constants.highlightSize.height)
                .offset(x: Constants.highlightX, y: Constants.highlightY)
        }
    }
}

private extension Constants {
    static let bodyColors: [Color] = [.init(red: 0.45, green: 0.78, blue: 0.95), .init(red: 0.25, green: 0.55, blue: 0.82)]
    static let darkColor: Color = .init(red: 0.22, green: 0.5, blue: 0.76)
    static let highlightColor: Color = .white.opacity(0.55)
    static let bodySize: CGSize = .init(width: 24, height: 22)
    static let bodyRadius: CGFloat = 5
    static let bodyX: CGFloat = -4
    static let bodyY: CGFloat = 4
    static let handleDiameter: CGFloat = 18
    static let handleWidth: CGFloat = 3
    static let handleTrimStart: CGFloat = 0.5
    static let handleTrimEnd: CGFloat = 1
    static let handleX: CGFloat = -4
    static let handleY: CGFloat = -5
    static let spoutSize: CGSize = .init(width: 18, height: 4)
    static let spoutAngle: Double = -35
    static let spoutX: CGFloat = 13
    static let spoutY: CGFloat = -1
    static let roseSize: CGSize = .init(width: 4, height: 8)
    static let roseX: CGFloat = 20
    static let roseY: CGFloat = -6
    static let highlightSize: CGSize = .init(width: 3, height: 12)
    static let highlightX: CGFloat = -12
    static let highlightY: CGFloat = 4
}
