//
//  ObjectTrackingViewModel.swift
//  guitAR
//
//  Created by Tom Bestvater on 17.05.25.
//

import Foundation
import SwiftUI
import RealityKit
import RealityKitContent
import ARKit

// ViewModel for managing AR object tracking logic
@MainActor class ObjectTrackingViewModel: ObservableObject {
    
    private var session = ARKitSession()
    private var objectTrackingProvider: ObjectTrackingProvider?
    let referenceObjectLoader = ReferenceObjectLoader()
    private var contentEntity = Entity()
    
    // Starts object tracking with loaded reference objects
    func startTracking() async -> ObjectTrackingProvider? {
        let referenceObjects = referenceObjectLoader.enabledReferenceObjects
        
        guard !referenceObjects.isEmpty else {
            fatalError("No reference objects to start tracking")
        }
        
        // Run a new provider every time when entering the immersive space.
        let objectTracking = ObjectTrackingProvider(referenceObjects: referenceObjects)
        do {
            try await session.run([objectTracking])
        } catch {
            print("Error: \(error)" )
            return nil
        }
        
        self.objectTrackingProvider = objectTracking
        return objectTracking
    }
    
    // Loads built-in reference objects from the bundle
    func loadReferenceObjects() async {
        await referenceObjectLoader.loadBuiltInReferenceObjects()
    }
    
    // Creates and returns a red sphere entity for visualization
    func setupContentEntity() async -> Entity {
        let mesh = MeshResource.generateSphere(radius: 0.1)
        
        var material = PhysicallyBasedMaterial()
        material.baseColor = .init(tint: .red)
        
        let entity = ModelEntity(mesh: mesh, materials: [material])
        
        entity.generateCollisionShapes(recursive: true)
        contentEntity.addChild(entity)
        
        return contentEntity
    }
    
    // Responds to object tracking updates and positions the entity
    func doObjectTrackingUpdates() async {
        guard let objectTrackingProvider else { print("No object tracking provider yet."); return; }
        
        for await anchorUpdates in objectTrackingProvider.anchorUpdates {
            let anchor = anchorUpdates.anchor
            let id = anchor.id
            
            switch anchorUpdates.event {
            case .added:
                print("Object Added!")
                guard anchor.isTracked else { print("Not yet tracked"); continue }
                let position = anchor.originFromAnchorTransform
                contentEntity.transform.matrix = position
            case .updated:
                print("object updated")
                let position = anchor.originFromAnchorTransform
                contentEntity.transform.matrix = position
            case .removed:
                print("Object removed: \(id)")
            }
        }
    }
}
