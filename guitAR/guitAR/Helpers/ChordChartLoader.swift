//
//  PlaybackLoader.swift
//  guitAR
//
//  Created by Julius Beutel on 17.05.25.
//

import Foundation

struct ChordChartLoader {
    static func loadChordChart(named name: String) -> ChordChart? {
        switch name {
        case "riptide":
            return riptidePlayback
        case "boulevard of broken dreams":
            return boulevardOfBrokenDreamsPlayback
        default:
            return nil
        }
    }
}
