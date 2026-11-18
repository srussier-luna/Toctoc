//
//  UpcomingPicker.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct UpcomingPicker: View {
    private let title: String
    private let selection: String
    private let options: [String]

    init(_ title: String, selection: String, options: [String]) {
        self.title = title
        self.selection = selection
        self.options = options
    }

    var body: some View {
        UpcomingSetting(title) {
            Picker(title, selection: .constant(selection)) {
                ForEach(options, id: \.self) { option in
                    Text(option)
                        .tag(option)
                }
            }
        }
    }
}
