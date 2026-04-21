//
//  chordPoint.swift
//  guitAR
//
//  Created by Lisa Salzer on 28.06.25.
//

import UIKit
import ARKit
import RealityKit


struct ChordPoint {
    let expectedFinger: HandSkeleton.JointName
    let originalColor: UIColor
    let entity: ModelEntity
}
