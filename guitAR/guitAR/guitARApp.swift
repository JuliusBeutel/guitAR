//
//  guitARApp.swift
//  guitAR
//
//  Created by Julius Beutel on 09.05.25.
//

import SwiftUI
import RealityKit
import RealityKitContent
import ARKit

@main
struct guitARApp: App {
    
    @State private var appModel = AppModel()
    @StateObject private var playbackManager = PlaybackManager()
    
    init() {
        BillboardComponent.registerComponent()
    }
    
    var body: some SwiftUI.Scene {
        WindowGroup {
            SongListView()
                .environment(appModel)
                .environmentObject(playbackManager)
        }
        
        ImmersiveSpace(id: appModel.immersiveSpaceID) {
            ImmersiveView(playbackManager: playbackManager)
                .environment(appModel)
                .environmentObject(playbackManager)
                .onAppear {
                    appModel.immersiveSpaceState = .open
                }
                .onDisappear {
                    appModel.immersiveSpaceState = .closed
                }
        }
        // Mixed passt gut zu Object Tracking + Passthrough
        .immersionStyle(selection: .constant(.mixed), in: .mixed)
        // Hände sichtbar lassen
        .upperLimbVisibility(.visible)
    }
}

