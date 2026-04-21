//
//  Riptide.swift
//  guitAR
//
//  Created by Julius Beutel on 16.05.25.
//

import Foundation

let riptidePlayback = ChordChart(
    bpm: 100,
    timeSignature: (beatsPerBar: 4, noteValue: 4),
    beatsPerChord: 2,
    tuning: "E A D G B E",
    difficulty: DifficultyLevel.beginner,
    key: "Bbm",
    sections: [
        .init(name: "intro", chords: ["Am", "G", "C", "C"]),
        .init(name: "verse", chords: ["Am", "G", "C", "C"]),
        .init(name: "prechorus", chords: ["Am", "G", "C", "C"]),
        .init(name: "chorus", chords: ["Am", "G", "C","C"]),
        .init(name: "interlude", chords: ["C", "C", "C", "C"]),
        .init(name: "bridge", chords: ["Am", "Am", "G", "G", "C", "C", "Fmaj7", "Fmaj7"])
    ],
    order: [
        .init(section: "intro", repeatCount: 2),
        .init(section: "verse", repeatCount: 4),
        .init(section: "prechorus", repeatCount: 2),
        .init(section: "chorus", repeatCount: 4),
        .init(section: "verse", repeatCount: 4),
        .init(section: "prechorus", repeatCount: 2),
        .init(section: "chorus", repeatCount: 4),
        .init(section: "interlude", repeatCount: 1), 
        .init(section: "bridge", repeatCount: 2),
        .init(section: "prechorus", repeatCount: 2),
        .init(section: "chorus", repeatCount: 12)
    ]
)
