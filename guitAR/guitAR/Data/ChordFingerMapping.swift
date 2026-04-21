//
//  Fingers.swift
//  guitAR
//
//  Created by Tom Bestvater on 29.05.25.
//

import ARKit

let chordFingerMapping: [String: Set<HandSkeleton.JointName>] = [
    "C": [.indexFingerTip, .middleFingerTip, .ringFingerTip],
    "D": [.indexFingerTip, .middleFingerTip, .ringFingerTip],
    "E": [.indexFingerTip, .middleFingerTip],
    "F": [.indexFingerTip, .middleFingerTip, .ringFingerTip, .littleFingerTip],
    "G": [.indexFingerTip, .middleFingerTip, .ringFingerTip],
    "A": [.indexFingerTip, .middleFingerTip, .ringFingerTip],
    "B": [.indexFingerTip, .middleFingerTip, .ringFingerTip, .littleFingerTip],
    "Cm": [.indexFingerTip, .middleFingerTip, .ringFingerTip, .littleFingerTip],
    "Dm": [.indexFingerTip, .middleFingerTip, .ringFingerTip],
    "Em": [.middleFingerTip, .ringFingerTip],
    "Fm": [.indexFingerTip, .middleFingerTip, .ringFingerTip],
    "Gm": [.indexFingerTip, .middleFingerTip, .ringFingerTip],
    "Am": [.indexFingerTip, .middleFingerTip, .ringFingerTip],
    "Bm": [.indexFingerTip, .middleFingerTip, .ringFingerTip, .littleFingerTip],
]
