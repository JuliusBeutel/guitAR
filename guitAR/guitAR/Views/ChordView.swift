//
//  ChordView.swift
//  guitAR
//
//  Created by Tom Bestvater on 22.05.25.
//

import SwiftUI
import RealityKit

struct ChordView: View {
    @EnvironmentObject var playbackManager: PlaybackManager
    
    var body: some View {
        VStack(spacing: 16) {
            // Chord Diagrams
            HStack(alignment: .bottom, spacing: 24) {
                VStack {
                    Text(playbackManager.currentChord)
                        .font(.title2)
                        .bold()
                        .foregroundColor(.black)
                    
                    Image(playbackManager.currentChord)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 140)
                }
                
                VStack {
                    Text(playbackManager.nextChord)
                        .font(.title2)
                        .bold()
                        .foregroundColor(.black)
                        .opacity(0.8)
                    
                    Image(playbackManager.nextChord)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 100)
                        .opacity(0.8)
                }
            }
            
            // Strumming Progress synced with audioPlayer
            TimelineView(.animation) { context in
                let currentTime = playbackManager.audioPlayer?.currentTime ?? 0
                let cycleDuration = playbackManager.beatDuration * 4
                let progress = currentTime.truncatingRemainder(dividingBy: cycleDuration) / cycleDuration
                
                ZStack {
                    let title = playbackManager.selectedSongTitle!
                    Image(title)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 35)
                            .opacity(0.5)
                        
                    Image(title)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 35)
                            .mask(
                                GeometryReader { geometry in
                                    Rectangle()
                                        .frame(width: geometry.size.width * progress, height: geometry.size.height)
                                }
                            )
                   
                }
                .padding(.top, 8)
            }
        }
        .padding(20)
        .background(.ultraThinMaterial)
        .cornerRadius(16)
    }
}

#Preview {
    ChordView().environmentObject(PlaybackManager())
}

