//
//  HandTrackingViewModel.swift
//  guitAR
//
//  Created by Tom Bestvater on 22.05.25.
//

import ARKit
import RealityKit
import RealityKitContent
import SwiftUI
import UIKit
import Combine

extension UIColor {
    convenience init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        
        let r: CGFloat
        let g: CGFloat
        let b: CGFloat
        let a: CGFloat
        switch hexSanitized.count {
        case 6:
            r = CGFloat((rgb & 0xFF0000) >> 16) / 255
            g = CGFloat((rgb & 0x00FF00) >> 8) / 255
            b = CGFloat(rgb & 0x0000FF) / 255
            a = 1.0
        case 8:
            r = CGFloat((rgb & 0xFF00_0000) >> 24) / 255
            g = CGFloat((rgb & 0x00FF_0000) >> 16) / 255
            b = CGFloat((rgb & 0x0000_FF00) >> 8) / 255
            a = CGFloat(rgb & 0x0000_00FF) / 255
        default:
            r = 1
            g = 1
            b = 1
            a = 1
        }
        
        self.init(red: r, green: g, blue: b, alpha: a)
    }
}

@MainActor
class HandTrackingViewModel: ObservableObject {
    private var cancellables = Set<AnyCancellable>()
    private let playbackManager: PlaybackManager
    
    private let session = ARKitSession()
    private let handTracking = HandTrackingProvider()
    private var contentEntity = Entity()
    
    private var fingerEntities: [HandAnchor.Chirality: [HandSkeleton.JointName: ModelEntity]] = [
        .left: [:]
    ]
    
    // Active ChordPoints visualised with the guitar neck
    var chordPoints: [ChordPoint] = []
    
    init(playbackManager: PlaybackManager) {
        self.playbackManager = playbackManager
        observeFingerChanges()
    }
    
    // Observes changes in the active fingers from the PlaybackManager
    private func observeFingerChanges() {
        playbackManager.$currentFingers
            .receive(on: RunLoop.main)
            .sink { [weak self] fingers in
                self?.updateFingerEntities(fingers)
            }
            .store(in: &cancellables)
    }
    
    // Creates fingertip entities for each tracked finger
    func createFingerEntities() {
        fingerEntities = [
            .left: [
                .indexFingerTip: createFingertip(name: fingerInfos[.index]!.name, color: fingerInfos[.index]!.color),
                .middleFingerTip: createFingertip(name: fingerInfos[.middle]!.name, color: fingerInfos[.middle]!.color),
                .ringFingerTip: createFingertip(name: fingerInfos[.ring]!.name, color: fingerInfos[.ring]!.color),
                .littleFingerTip: createFingertip(name: fingerInfos[.pinky]!.name, color: fingerInfos[.pinky]!.color),
                .thumbTip: createFingertip(name: fingerInfos[.thumb]!.name, color: fingerInfos[.thumb]!.color)
            ]
        ]
    }
    
    // Starts the ARKit session with hand tracking
    func runSession() async {
        do {
            try await session.run([handTracking])
        } catch {
            print("Failed to run ARKitSession: \(error)")
        }
    }
    
    // Adds fingertip entities to the scene and updates visibility
    func setupContentEntity() -> Entity {
        createFingerEntities()
        
        // Add entities to the root only once
        for chirality in fingerEntities.values {
            for fingerTip in chirality.values {
                contentEntity.addChild(fingerTip)
            }
        }
        
        // Show only the current chord's fingers
        updateFingerEntities(playbackManager.currentFingers)
        
        return contentEntity
    }
    
    // Shows/hides finger entities based on current chord fingers
    private func updateFingerEntities(_ fingers: Set<HandSkeleton.JointName>) {
        for chirality in [HandAnchor.Chirality.left, .right] {
            for (joint, entity) in fingerEntities[chirality] ?? [:] {
                if joint == .thumbTip {
                    entity.isEnabled = true
                } else {
                    entity.isEnabled = fingers.contains(joint)
                }
            }
        }
    }
    
    // Updates finger tip positions and checks for chord point collisions
    func doHandUpdates() async {
        for await handAnchorUpdate in handTracking.anchorUpdates {
            let handAnchor = handAnchorUpdate.anchor
            
            let jointNames: [HandSkeleton.JointName] = [
                .indexFingerTip, .middleFingerTip, .ringFingerTip,
                .littleFingerTip, .thumbTip,
            ]
            
            for jointName in jointNames {
                guard let joint = handAnchor.handSkeleton?.joint(jointName) else { continue }
                
                let worldTransform = getFingerTipInWorldSpace(handAnchor: handAnchor, tip: joint)
                fingerEntities[handAnchor.chirality]?[jointName]?.transform.matrix = worldTransform
                
                // Check if this finger is near a chord point
                for point in chordPoints where point.expectedFinger == jointName {
                    let fingerPos = simd_make_float3(worldTransform.columns.3)
                    let pointPos = point.entity.position(relativeTo: nil)
                    let distance = simd_distance(fingerPos, pointPos)
                    
                    if distance < 0.012 {
                        highlight(point)
                    } else {
                        resetHighlight(point)
                    }
                }
            }
        }
    }
    
    // Computes fingertip transform in world coordinates
    private func getFingerTipInWorldSpace(handAnchor: HandAnchor, tip: HandSkeleton.Joint) -> float4x4 {
        let handInWorldSpace = handAnchor.originFromAnchorTransform
        let tipRelativeToHand = tip.anchorFromJointTransform
        return handInWorldSpace * tipRelativeToHand
    }
    
    // Creates a colored sphere to represent a fingertip
    private func createFingertip(name: String, color: UIColor? = nil) -> ModelEntity {
        let entity: ModelEntity
        
        if let color = color {
            let mesh = MeshResource.generateSphere(radius: 0.008)
            var material = PhysicallyBasedMaterial()
            material.baseColor = .init(tint: color)
            entity = ModelEntity(mesh: mesh, materials: [material])
        } else {
            entity = ModelEntity()
        }
        
        entity.name = name
        return entity
    }
    
    // Highlights the chord point when the correct finger is near
    private func highlight(_ point: ChordPoint) {
        let boostedColor = intenseColor(point.originalColor, boost: 1)
        let material = SimpleMaterial(color: boostedColor, isMetallic: false)
        point.entity.model?.materials = [material]
        
        // Enlarges the point without moving its position
        point.entity.scale = SIMD3<Float>(repeating: 1.5)
    }
    
    // Boosts saturation and brightness of a color
    private func intenseColor(_ color: UIColor, boost: CGFloat = 0.5) -> UIColor {
        var hue: CGFloat = 0
        var saturation: CGFloat = 0
        var brightness: CGFloat = 0
        var alpha: CGFloat = 0
        
        if color.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha) {
            return UIColor(
                hue: hue,
                saturation: min(saturation + boost, 1.0),
                brightness: min(brightness + boost, 1.0),
                alpha: alpha
            )
        }
        
        return color
    }
    
    // Resets the chord point to its original state
    private func resetHighlight(_ point: ChordPoint) {
        let originalMaterial = SimpleMaterial(color: point.originalColor, isMetallic: false)
        point.entity.model?.materials = [originalMaterial]
        
        point.entity.scale = SIMD3<Float>(repeating: 1.0)
    }
}
