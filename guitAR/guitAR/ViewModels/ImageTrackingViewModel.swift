//
//  ImageTrackingViewModel.swift
//  guitAR
//
//  Created by Julius Beutel on 02.06.25.
//

import Foundation
import ARKit
import RealityKit
import SwiftUICore
import Combine

@MainActor
class ImageTrackingViewModel: ObservableObject {
    
    let playbackManager: PlaybackManager
    let handTrackingViewModel: HandTrackingViewModel
    
    // Fretboard geometry
    let boardWidth: Float = 0.05
    let fretDistances: [Float] = [3.8, 3.4, 3.3, 3.1, 3.0].map { $0 / 100 }
    
    private var cancellables = Set<AnyCancellable>()
    
    // Chord update subscription
    init(playbackManager: PlaybackManager, handTrackingViewModel: HandTrackingViewModel) {
        self.playbackManager = playbackManager
        self.handTrackingViewModel = handTrackingViewModel
        playbackManager.$currentChord
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.updateChordVisualization()
            }
            .store(in: &cancellables)
    }
    
    var session = ARKitSession()
    var imageInfo: ImageTrackingProvider?
    var imageAnchors: [UUID: ImageAnchor] = [:]
    var entityMap: [UUID: Entity] = [:]
    var rootEntity: Entity?
    
    @Published var lastTrackedEntity: Entity?
    
    // Starts tracking images and updates anchors
    func startTracking(referenceGroupName: String, in root: Entity) async {
        guard ImageTrackingProvider.isSupported else {
            print("Image Tracking not supported")
            return
        }
        
        self.rootEntity = root
        let referenceImages = ReferenceImage.loadReferenceImages(inGroupNamed: referenceGroupName)
        let newImageInfo = ImageTrackingProvider(referenceImages: referenceImages)
        self.imageInfo = newImageInfo
        
        do {
            session = ARKitSession() // recreate session to fully reset
            try await session.run([newImageInfo])
            
            for await update in newImageInfo.anchorUpdates {
                await MainActor.run {
                    self.updateImage(update.anchor)
                }
            }
        } catch {
            print("Failed to start image tracking: \(error)")
        }
    }
    
    func stopTracking() async {
        session = ARKitSession() // force fresh session
        imageInfo = nil
        imageAnchors.removeAll()
        entityMap.removeAll()
        lastTrackedEntity = nil
    }
    
    @MainActor
    func updateImage(_ anchor: ImageAnchor) {
        imageAnchors[anchor.id] = anchor
        
        if entityMap[anchor.id] == nil {
            let anchorEntity = Entity()
            entityMap[anchor.id] = anchorEntity
            rootEntity?.addChild(anchorEntity)
            lastTrackedEntity = anchorEntity
            
            anchorEntity.addChild(createImageOverlayPlane(size: 0.05))
            anchorEntity.addChild(addFretboardVisualization())
        }
        
        if anchor.isTracked {
            entityMap[anchor.id]?.transform = Transform(matrix: anchor.originFromAnchorTransform)
        }
    }
    
    private func createImageOverlayPlane(size: Float) -> ModelEntity {
        let planeMesh = MeshResource.generatePlane(width: size, depth: size)
        let material = SimpleMaterial(color: .white.withAlphaComponent(0.4), isMetallic: false)
        let planeEntity = ModelEntity(mesh: planeMesh, materials: [material])
        planeEntity.position = .zero
        return planeEntity
    }
    
    private func addFretboardVisualization() -> Entity {
        let fretboard = Entity()
        fretboard.name = "fretboard"
        fretboard.orientation = simd_quatf(angle: -.pi / 2, axis: [1, 0, 0])
        fretboard.position = SIMD3<Float>(0, 0, 0.024)
        
        let boardLength = fretDistances.reduce(0, +)
        let boardMesh = MeshResource.generatePlane(width: boardWidth, depth: boardLength)
        let boardMaterial = SimpleMaterial(color: .clear, isMetallic: false)
        let boardVisual = ModelEntity(mesh: boardMesh, materials: [boardMaterial])
        boardVisual.position = SIMD3<Float>(0, 0, boardLength / 2)
        fretboard.addChild(boardVisual)
        
        var currentZ: Float = 0
        for spacing in fretDistances {
            currentZ += spacing
            let lineMesh = MeshResource.generatePlane(width: boardWidth, depth: 0.001)
            let lineMaterial = SimpleMaterial(color: .black, isMetallic: false)
            let line = ModelEntity(mesh: lineMesh, materials: [lineMaterial])
            line.position = SIMD3<Float>(0, 0.0001, currentZ)
            fretboard.addChild(line)
        }
        
        return fretboard
    }
    
    //Chord Update Handling
    private func updateChordVisualization() {
        for anchorEntity in entityMap.values {
            if let fretboard = anchorEntity.findEntity(named: "fretboard") {
                fretboard.findEntity(named: "chordOverlay")?.removeFromParent()
                
                ChordVisualizer.visualizeChord(
                    playbackManager: playbackManager,
                    in: fretboard,
                    boardWidth: boardWidth,
                    fretDistances: fretDistances,
                    handTrackingViewModel: handTrackingViewModel
                )
            }
        }
    }
}
