//
//  Boulevard of Broken Dreams.swift
//  guitAR
//
//  Created by Tom Bestvater on 28.06.25.
//

import Foundation

let boulevardOfBrokenDreamsPlayback = ChordChart(
    bpm: 83,
    timeSignature: (beatsPerBar: 4, noteValue: 4),
    beatsPerChord: 2,
    tuning: "E A D G B E",
    difficulty: DifficultyLevel.intermediate,
    key: "Fm",
    sections: [
        .init(name: "intro", chords: ["Em", "G", "D", "A"]),
        .init(name: "verse", chords: ["Em", "G", "D", "A"]),
        .init(name: "chorus", chords: ["C", "G", "D","Em"]),
        .init(name: "chorusEnd", chords: ["C", "G", "B7","B7"]),
        .init(name: "interlude", chords: ["Em", "G", "D", "A"]),
        .init(name: "solo", chords: ["C", "G", "D","Em"]),
        .init(name: "soloEnd", chords: ["C", "G", "B7","B7","B7","B7"]),
        .init(name: "outro", chords: ["Em", "C", "D", "A", "G", "D"]),
    ],
    order: [
        .init(section: "intro", repeatCount: 2),
        .init(section: "verse", repeatCount: 2),
        .init(section: "interlude", repeatCount: 1),
        .init(section: "verse", repeatCount: 2),
        .init(section: "interlude", repeatCount: 2),
        .init(section: "chorus", repeatCount: 3),
        .init(section: "chorusEnd", repeatCount: 1),
        .init(section: "interlude", repeatCount: 2),
        .init(section: "verse", repeatCount: 2),
        .init(section: "interlude", repeatCount: 1),
        .init(section: "verse", repeatCount: 2),
        .init(section: "interlude", repeatCount: 2),
        .init(section: "chorus", repeatCount: 3),
        .init(section: "chorusEnd", repeatCount: 1),
        .init(section: "interlude", repeatCount: 2),
        .init(section: "solo", repeatCount: 3),
        .init(section: "soloEnd", repeatCount: 1),
        .init(section: "verse", repeatCount: 2),
        .init(section: "chorus", repeatCount: 3),
        .init(section: "soloEnd", repeatCount: 1),
        .init(section: "outro", repeatCount: 4),
    ]
)

