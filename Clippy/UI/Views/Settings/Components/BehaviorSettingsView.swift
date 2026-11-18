//
//  BehaviorSettingsView.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct BehaviorSettingsView: View {
    var body: some View {
        Form {
            UpcomingPicker("Ouvrir les sessions dans", selection: Constants.sessionApp, options: Constants.sessionApps)
                .pickerStyle(.menu)
        }
        .formStyle(.grouped)
    }
}

private extension Constants {
    static let sessionApp: String = "Claude"
    static let sessionApps: [String] = ["Claude", "Terminal"]
}
