//
//  UpcomingSetting.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct UpcomingSetting<Control: View>: View {
    private let title: String
    private let control: Control

    init(_ title: String, @ViewBuilder control: () -> Control) {
        self.title = title
        self.control = control()
    }

    var body: some View {
        LabeledContent(title) {
            HStack {
                Text("Bientôt")
                    .foregroundStyle(.secondary)
                control
                    .labelsHidden()
            }
        }
        .disabled(true)
    }
}
