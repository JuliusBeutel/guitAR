//
//  Song.swift
//  guitAR
//
//  Created by Julius Beutel on 09.05.25.
//

import Foundation

struct Song: Identifiable, Hashable {
    let id: UUID
    let title: String
    let artist: String
    let tuning: String
    let key: String
    let bpm: String
    let chords: [String]
    let difficulty: DifficultyLevel
}
