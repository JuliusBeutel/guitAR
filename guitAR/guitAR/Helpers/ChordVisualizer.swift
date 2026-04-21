//
//  ChordVisualizer.swift
//  guitAR
//
//  Created by Julius Beutel on 06.06.25.
//

import Foundation
import RealityKit
import UIKit

// A utility class to visualize chord finger positions on a virtual guitar fretboard.
class ChordVisualizer {
    
    // Visualizes the current chord by placing colored spheres on the fretboard entity.
    static func visualizeChord(
        playbackManager: PlaybackManager,
        in fretboardEntity: Entity,
        boardWidth: Float,
        fretDistances: [Float],
        handTrackingViewModel: HandTrackingViewModel
    ) {
        // Get finger positions for the current chord
        guard let positions = chordShapes[playbackManager.currentChord] else {
            print("Unknown chord: \(playbackManager.currentChord)")
            return
        }
        
        // Calculate absolute Z positions for each fret
        var zPositions: [Float] = []
        var currentZ: Float = 0
        for spacing in fretDistances {
            currentZ += spacing
            zPositions.append(currentZ)
        }
        
        // Create container entity for all chord markers
        let chordOverlay = Entity()
        chordOverlay.name = "chordOverlay"
        
        var chordPoints: [ChordPoint] = []
        
        for pos in positions {
            // Determine color based on finger info
            let color = fingerInfos[pos.finger]?.color ?? .gray
            let sphere = ModelEntity(
                mesh: .generateSphere(radius: 0.005),
                materials: [SimpleMaterial(color: color, isMetallic: false)]
            )
            
            // Calculate 3D position on fretboard:
            // X = based on string index
            // Y = lifted slightly above surface
            // Z = in front of the corresponding fret
            let x = (-Float(pos.string - 1) * 0.01) + boardWidth / 2
            let y: Float = 0.002
            let z = pos.fret > 0 ? zPositions[pos.fret - 1] - fretDistances[pos.fret - 1] / 2 : 0
            
            sphere.position = SIMD3<Float>(x, y, z)
            sphere.name = "chordPoint_\(pos.name)"
            
            chordOverlay.addChild(sphere)
            
            // Add to list for hand tracking comparison
            let chordPoint = ChordPoint(
                expectedFinger: pos.jointName,
                originalColor: color,
                entity: sphere
            )
            chordPoints.append(chordPoint)
        }
        
        // Attach chord overlay to the fretboard
        fretboardEntity.addChild(chordOverlay)
        
        let capturedChordPoints = chordPoints
        
        // Send chord points to the hand tracking view model on the main thread
        Task {
            await MainActor.run {
                handTrackingViewModel.chordPoints = capturedChordPoints
            }
        }
    }
}
