//
//  SongsDB.swift
//  guitAR
//
//  Created by Julius Beutel on 09.05.25.
//


import Foundation

struct SongsDB {
    static func getSongs() -> [Song] {
        return [
            createSong(title: "Riptide", artist: "Vance Joy"),
            createSong(title: "Boulevard of Broken Dreams", artist: "Green Day")
        ]
    }
    
    private static func createSong(title: String, artist: String) -> Song {
        let chart = ChordChartLoader.loadChordChart(named: title.lowercased())
        let bpmString = chart != nil ? "\(chart!.bpm)" : "-"
        let tuning = chart != nil ? "\(chart!.tuning)" : "-"
        let key = chart != nil ? "\(chart!.key)" : "-"
        let difficulty: DifficultyLevel = chart != nil ? chart!.difficulty : DifficultyLevel.beginner
        
        let uniqueChords = chart?.sections.flatMap { $0.chords }.reduce(into: Set<String>()) { $0.insert($1) } ?? []
        
        return Song(
            id: UUID(),
            title: title,
            artist: artist,
            tuning: tuning,
            key: key,
            bpm: bpmString,
            chords: Array(uniqueChords),
            difficulty: difficulty
        )
    }
}
