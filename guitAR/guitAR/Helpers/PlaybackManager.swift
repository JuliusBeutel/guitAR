//
//  PlaybackManager.swift
//  guitAR
//
//  Created by Julius Beutel on 16.05.25.
//

import Foundation
import AVFoundation
import Combine
import ARKit
import SwiftUI

// Handles audio playback, chord synchronization and tick/count-in logic
class PlaybackManager: ObservableObject {
    @Published var currentChord: String = "" {
        didSet {
            // Update finger joints when chord changes
            currentFingers = chordFingerMapping[currentChord] ?? []
        }
    }
    
    @Published var currentFingers: Set<HandSkeleton.JointName> = []
    @Published var nextChord: String = ""
    @Published var selectedChordChart: ChordChart?
    @Published var beatDuration: TimeInterval = 0
    @Published var selectedSongTitle: String?
    
    public var audioPlayer: AVAudioPlayer?
    
    private var chordEvents: [(TimeInterval, String)] = []
    private var eventIndex = 0
    
    private var tickCount = 0
    private var totalTicks = 4
    private var tickInterval: TimeInterval = 0.5
    private var timer: Timer?
    
    private var displayLink: CADisplayLink?
    
    // Starts playback of the given song and sets up chord timing
    func startPlayback(audioFileName: String, chordChart: ChordChart) {
        chordEvents = generateChordEvents(from: chordChart)
        eventIndex = 0
        currentChord = ""
        
        guard let url = Bundle.main.url(forResource: audioFileName, withExtension: "mp3") else {
            print("Audio File not Found!: \(audioFileName).mp3")
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
            startDisplayLink()
        } catch {
            print("Error on Playback: \(error)")
        }
    }
    
    // Plays a metronome count-in before starting playback
    func playWithCountIn(audioFileName: String, chordChart: ChordChart) {
        // Calculate tick interval from BPM
        let bpm = selectedChordChart!.bpm
        tickInterval = 60.0 / Double(bpm)
        
        // Number of ticks corresponds to beats per bar
        totalTicks = selectedChordChart!.timeSignature.beatsPerBar
        
        tickCount = 0
        timer = Timer.scheduledTimer(withTimeInterval: tickInterval, repeats: true) { [weak self] _ in
            self?.playTick()
            if(self!.tickCount > self!.totalTicks){
                self!.startPlayback(audioFileName: audioFileName, chordChart: chordChart)
            }
        }
    }
    
    // Stops playback and resets state
    func stopPlayback() {
        audioPlayer?.stop()
        audioPlayer = nil
        displayLink?.invalidate()
        displayLink = nil
        currentChord = ""
        eventIndex = 0
    }
    
    // Uses CADisplayLink to update chord display in sync with audio
    private func startDisplayLink() {
        displayLink?.invalidate()
        displayLink = CADisplayLink(target: self, selector: #selector(updatePlayback))
        displayLink?.add(to: .main, forMode: .common)
    }
    
    // Updates the current chord based on playback time
    @objc private func updatePlayback() {
        guard let player = audioPlayer, eventIndex < chordEvents.count else { return }
        
        let currentTime = player.currentTime
        
        while eventIndex < chordEvents.count,
              chordEvents[eventIndex].0 <= currentTime {
            currentChord = chordEvents[eventIndex].1
            eventIndex += 1
            nextChord = eventIndex < chordEvents.count ? chordEvents[eventIndex].1 : ""
        }
    }
    
    // Generates timed chord events from a chord chart
    private func generateChordEvents(from chart: ChordChart) -> [(TimeInterval, String)] {
        self.beatDuration = 60.0 / chart.bpm
        let beatsPerChord = chart.beatsPerChord
        var currentBeat = 0
        var events: [(TimeInterval, String)] = []
        
        // Map section names to their chord sequences
        let sectionMap = Dictionary(uniqueKeysWithValues: chart.sections.map { ($0.name, $0.chords) })
        
        for entry in chart.order {
            guard let chords = sectionMap[entry.section] else { continue }
            
            for _ in 0..<entry.repeatCount {
                for chord in chords {
                    let time = Double(currentBeat) * self.beatDuration
                    events.append((time, chord))
                    currentBeat += beatsPerChord
                }
            }
        }
        
        return events
    }
    
    // Plays a single metronome tick
    private func playTick() {
        guard let url = Bundle.main.url(forResource: "drumstick_sound", withExtension: "m4a") else {
            print("Tick sound file not found.")
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
        } catch {
            print("Error playing tick: \(error)")
        }
        
        tickCount += 1
        if tickCount > totalTicks {
            timer?.invalidate()
            timer = nil
        }
    }
}
