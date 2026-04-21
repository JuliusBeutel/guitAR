//
//  SongListView.swift
//  guitAR
//
//  Created by Julius Beutel on 09.05.25.
//

import SwiftUI
import RealityKit

// Displays a list of songs with navigation to a detailed preview
struct SongListView: View {
    let songs = SongsDB.getSongs()
    
    var body: some View {
        NavigationStack {
            List(songs) { song in
                NavigationLink(value: song) {
                    SongListEntry(song: song)
                }
            }
            .navigationTitle("All Songs")
            .navigationDestination(for: Song.self) { song in
                SongPreviewView(song: song)
            }
        }
    }
}

#Preview(windowStyle: .automatic) {
    NavigationStack {
        SongListView()
            .environment(AppModel())
    }
}

