//
//  SongListEntry.swift
//  guitAR
//
//  Created by Julius Beutel on 09.05.25.
//

import SwiftUI

struct SongListEntry: View {
    let song: Song
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(song.title)
                .font(.headline)
            Text(song.artist)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Text("Level: \(song.difficulty)")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding(.vertical, 8)
    }
}
