//
//  VolumeMoodBadge.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeMoodBadge: View {
    let mood: Mood

    var body: some View {
        switch mood {
        case .idle:
            EmptyView()
        case .working:
            VolumeLaptopBadge()
        case .finished:
            VolumeCheckBadge()
        case .waiting:
            VolumeClockBadge()
        case .failed:
            VolumeSweatBadge()
        }
    }
}
