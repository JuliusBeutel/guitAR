//
//  Playback.swift
//  guitAR
//
//  Created by Julius Beutel on 16.05.25.
//

import Foundation

struct ChordChart {
    let bpm: Double
    let timeSignature: (beatsPerBar: Int, noteValue: Int)
    let beatsPerChord: Int
    let tuning: String
    let difficulty: DifficultyLevel
    let key: String
    let sections: [Section]
    let order: [OrderEntry]
    
    struct Section {
        let name: String
        let chords: [String]
    }
    
    struct OrderEntry {
        let section: String
        let repeatCount: Int
    }
}

