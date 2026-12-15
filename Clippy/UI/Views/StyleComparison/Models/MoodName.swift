//
//  MoodName.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

struct MoodName {
    let text: String

    init(_ mood: Mood) {
        switch mood {
        case .idle: text = "Repos"
        case .working: text = "Travaille"
        case .finished: text = "Fini"
        case .waiting: text = "T'attend"
        case .failed: text = "Oups"
        }
    }
}
