//
//  StyleComparisonView.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct StyleComparisonView: View {
    @Bindable private var store: CharacterStore
    @State private var mood: Mood = .idle
    @State private var accessory: AccessoryKind?

    init(store: CharacterStore) {
        self.store = store
    }

    var body: some View {
        VStack(spacing: .zero) {
            controls
                .padding(Constants.padding)
            Divider()
            ScrollView {
                Grid(horizontalSpacing: Constants.spacing, verticalSpacing: Constants.spacing) {
                    GridRow {
                        Color.clear
                            .gridCellUnsizedAxes([.horizontal, .vertical])
                        ForEach(CharacterStyle.allCases, id: \.self) { style in
                            StyleColumnHeader(style: style, isApplied: style == store.style) {
                                store.style = style
                            }
                        }
                    }
                    ForEach(CharacterKind.allCases, id: \.self) { kind in
                        GridRow {
                            Text(CharacterName(kind).text)
                                .font(.headline)
                                .gridColumnAlignment(.leading)
                            ForEach(CharacterStyle.allCases, id: \.self) { style in
                                StyleComparisonCell(kind: kind, style: style, mood: mood, accessory: accessory, isApplied: style == store.style)
                            }
                        }
                    }
                }
                .padding(Constants.padding)
            }
        }
        .frame(minWidth: Constants.minSize.width, minHeight: Constants.minSize.height)
        .background(Constants.backgroundColor)
    }

    private var controls: some View {
        HStack(spacing: Constants.spacing) {
            Picker("Émotion", selection: $mood) {
                ForEach(Mood.allCases, id: \.self) { mood in
                    Text(MoodName(mood).text)
                        .tag(mood)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier(Constants.moodPickerIdentifier)
            Picker("Accessoire", selection: $accessory) {
                Text("Aucun")
                    .tag(AccessoryKind?.none)
                ForEach(AccessoryKind.allCases, id: \.self) { accessory in
                    Text(AccessoryName(accessory).text)
                        .tag(AccessoryKind?.some(accessory))
                }
            }
            .fixedSize()
            .accessibilityIdentifier(Constants.accessoryPickerIdentifier)
        }
    }
}

private extension Constants {
    static let padding: CGFloat = 16
    static let spacing: CGFloat = 12
    static let minSize: CGSize = .init(width: 620, height: 640)
    static let backgroundColor: Color = .init(red: 0.91, green: 0.93, blue: 0.96)
    static let moodPickerIdentifier: String = "clippy.comparison.moodPicker"
    static let accessoryPickerIdentifier: String = "clippy.comparison.accessoryPicker"
}
