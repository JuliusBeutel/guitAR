//
//  ImmersiveView.swift
//  guitAR
//
//  Created by Julius Beutel on 09.05.25.
//

import ARKit
import RealityKit
import RealityKitContent
import SwiftUI

struct ImmersiveView: View {
    @Environment(AppModel.self) var appModel
    @StateObject var handTrackingViewModel: HandTrackingViewModel
    @StateObject var imageTrackingViewModel: ImageTrackingViewModel
    @State private var infoText: String? = "Searching for marker image ..."
    @State private var chordAttachment: Entity?
    var root = Entity()
    @EnvironmentObject var playbackManager: PlaybackManager
    
    
    init(playbackManager: PlaybackManager) {
        let handTrackingVM = HandTrackingViewModel(playbackManager: playbackManager)
        _handTrackingViewModel = StateObject(wrappedValue: handTrackingVM)
        _imageTrackingViewModel = StateObject(
            wrappedValue: ImageTrackingViewModel(
                playbackManager: playbackManager,
                handTrackingViewModel: handTrackingVM
            )
        )
    }
    
    var body: some View {
        RealityView { content, attachments in
            // Add root-entity 
            content.add(root)
            
            // Create hand-tracking entity
            let handTrackingEntity = handTrackingViewModel.setupContentEntity()
            
            // marker image status text
            if let labelAttachment = attachments.entity(for: "markerStatusLabel") {
                labelAttachment.transform.translation = SIMD3<Float>(0, 1, -1)
                labelAttachment.components.set(BillboardComponent())
                root.addChild(labelAttachment)
            }
            if chordAttachment == nil,
               let attachmentEntity = attachments.entity(for: "markerChordLabel") {
                chordAttachment = attachmentEntity
            }
            
            // Attach hand entity to root
            root.addChild(handTrackingEntity)
            
            // Start handtracking
            Task {
                await handTrackingViewModel.runSession()
                await handTrackingViewModel.doHandUpdates()
            }
            
            // Start imagetracking
            Task {
                await imageTrackingViewModel.stopTracking()
                await imageTrackingViewModel.startTracking(referenceGroupName: "MarkerImages", in: root)
            }
        } attachments: {
            Attachment(id: "markerChordLabel") {
                ChordView()
            }
            Attachment(id: "markerStatusLabel") {
                if(infoText != nil){
                    Text(infoText!)
                        .font(.title)
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(12)
                }
            }
            
        }
        // Deactivate home menu
        .persistentSystemOverlays(.hidden)
        // Visibility of hands
        .upperLimbVisibility(.visible)
        .onAppear {
            appModel.immersiveSpaceState = .open
        }
        
        .onDisappear {
            appModel.immersiveSpaceState = .closed
            playbackManager.stopPlayback()
            infoText = nil
            Task {
                await imageTrackingViewModel.stopTracking()
            }
        }
        // Marker image detected
        .onChange(of: imageTrackingViewModel.lastTrackedEntity) {
            if infoText != nil {
                infoText = nil
                if let chordChart = playbackManager.selectedChordChart,
                   let audio = playbackManager.selectedSongTitle {
                    playbackManager.playWithCountIn(audioFileName: audio, chordChart: chordChart)
                }
            }
            
            if let markerEntity = imageTrackingViewModel.lastTrackedEntity,
               let chord = chordAttachment,
               chord.parent == nil {
                
                chord.transform.translation = SIMD3<Float>(0.2, 0, -0.1)
                chord.transform.scale = SIMD3<Float>(1, 1, 1)
                chord.components.set(BillboardComponent())
                markerEntity.addChild(chord)
            }
        }
    }
}

#Preview {
    let playbackManager = PlaybackManager()
    ImmersiveView(playbackManager: playbackManager)
        .environment(AppModel())
        .environmentObject(playbackManager)
}
