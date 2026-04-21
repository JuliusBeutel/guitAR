import AVFoundation
import SwiftUI

struct SongPreviewView: View {
    @EnvironmentObject var playbackManager: PlaybackManager
    @Environment(AppModel.self) private var appModel
    @State private var isPlaying = false
    @State private var audioPlayer: AVAudioPlayer?
    @State private var useMetronome = false
    
    var isSessionRunning: Bool {
        appModel.immersiveSpaceState == .open
    }

    
    let song: Song
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            // Header with title and artist info
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(song.title)
                        .font(.extraLargeTitle)
                        .fontWeight(.bold)
                    
                    Text("by \(song.artist)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Start controls (toggle + button), only shown when session is not running
                if !isSessionRunning {
                    HStack(alignment: .top, spacing: 32) {
                        // Toggle for using metronome
                        Toggle(isOn: $useMetronome) {
                            Text("Metronome")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                        .toggleStyle(SwitchToggleStyle(tint: .white))
                        .frame(maxWidth: 160)
                        .padding(.top, 6)
                        
                        // StartButton component (starts a session)
                        StartButton(
                            songName: song.title.lowercased(),
                            metronome: useMetronome
                        )
                    }
                } else {
                    // If session is running, show StartButton with updated behavior
                    StartButton(
                        songName: song.title.lowercased(),
                        metronome: useMetronome
                    )
                }
            }
            
            Divider()
            
            // Song metadata
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Difficulty: \(song.difficulty.rawValue)")
                        .font(.headline)
                    Text("Tuning: \(song.tuning)")
                        .font(.headline)
                    Text("Key: \(song.key)")
                        .font(.headline)
                    Text("BPM: \(song.bpm)")
                        .font(.headline)
                }
                
                Spacer()
                
                // Playback preview for strumming pattern (only if session is not running)
                if !isSessionRunning {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 12) {
                            // Play/pause button for strumming pattern
                            Button(action: {
                                togglePlayback()
                            }) {
                                Image(
                                    systemName: isPlaying
                                    ? "pause.circle.fill"
                                    : "play.circle.fill"
                                )
                                .resizable()
                                .scaledToFit()
                                .frame(width: 20, height: 20)
                                .foregroundColor(.white)
                            }
                            .buttonStyle(.plain)
                            
                            Text("Strumming Pattern")
                                .font(.headline)
                                .foregroundColor(.white)
                        }

                        Image(song.title.lowercased())
                            .resizable()
                            .renderingMode(.template)
                            .scaledToFit()
                            .frame(height: 50)
                            .foregroundColor(.white)
                    }
                }
            }
            
            Divider()
            
            // Chords section
            Text("Chords")
                .font(.title3)
                .bold()
            
            // Horizontal scroll view of chord cards
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(song.chords, id: \.self) { chord in
                        ChordCard(chord: chord)
                    }
                }
            }
            
            Spacer()
        }
        .padding(32)
        .navigationBarBackButtonHidden(isSessionRunning)  // Hide back button during session
        .toolbar {
            // Keep space in toolbar if back button is hidden
            if isSessionRunning {
                ToolbarItem(placement: .navigationBarLeading) {
                    Color.clear.frame(width: 44, height: 44)
                }
            }
        }
    }
    
    // Toggles playback of the song’s strumming pattern audio file
    private func togglePlayback() {
        if isPlaying {
            // Stop the audio
            audioPlayer?.stop()
            isPlaying = false
        } else {
            // Load and play the audio
            if let url = Bundle.main.url(
                forResource: "\(song.title.lowercased())_strumming_pattern",
                withExtension: "mp3"
            ) {
                do {
                    audioPlayer = try AVAudioPlayer(contentsOf: url)
                    audioPlayer?.numberOfLoops = -1  // loop forever
                    audioPlayer?.play()
                    isPlaying = true
                } catch {
                    print("Failed to play audio: \(error)")
                }
            } else {
                print("Audio file not found.")
            }
        }
    }
}

// Preview for SwiftUI Canvas
#Preview {
    let playbackManager = PlaybackManager()
    
    NavigationView {
        SongPreviewView(
            song: Song(
                id: UUID(),
                title: "Boulevard of Broken Dreams",
                artist: "Green Day",
                tuning: "E A D G B E",
                key: "Bbm",
                bpm: "100",
                chords: ["C", "G", "Am"],
                difficulty: .beginner
            )
        )
        .environmentObject(playbackManager)
    }
}
