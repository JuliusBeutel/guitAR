import SwiftUI

//
//  StartButton.swift
//  guitAR
//
//  Created by Julius Beutel on 09.05.25.
//

struct StartButton: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismissImmersiveSpace) private var dismissImmersiveSpace
    @Environment(\.openImmersiveSpace) private var openImmersiveSpace
    @EnvironmentObject private var playbackManager: PlaybackManager
    
    let songName: String
    let metronome: Bool
    
    var body: some View {
        Button {
            Task { @MainActor in
                switch appModel.immersiveSpaceState {
                case .open:
                    // Close immersive space if currently open
                    appModel.immersiveSpaceState = .inTransition
                    await dismissImmersiveSpace()
                    appModel.immersiveSpaceState = .closed
                    
                case .closed:
                    // Choose correct audio file name
                    let audioFileName = metronome ? "\(songName)_metronome" : songName
                    
                    // Try loading chord chart
                    if let chordChart = ChordChartLoader.loadChordChart(named: songName) {
                        playbackManager.selectedChordChart = chordChart
                        playbackManager.selectedSongTitle = audioFileName
                    } else {
                        print("Chord chart for '\(songName)' not found!")
                        appModel.immersiveSpaceState = .closed
                        return
                    }
                    
                    // Open immersive space
                    appModel.immersiveSpaceState = .inTransition
                    let result = await openImmersiveSpace(id: appModel.immersiveSpaceID)
                    if result != .opened {
                        appModel.immersiveSpaceState = .closed
                    }
                    
                case .inTransition:
                    break
                }
            }
        } label: {
            // Toggle button label based on immersive space state
            Text(appModel.immersiveSpaceState == .open ? "Stop" : "Start")
        }
        .disabled(appModel.immersiveSpaceState == .inTransition)
        .animation(.none, value: 0)
        .fontWeight(.semibold)
    }
}
