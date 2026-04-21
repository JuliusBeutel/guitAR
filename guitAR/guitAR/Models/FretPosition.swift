//
//  FretPosition.swift
//  guitAR
//
//  Created by Julius Beutel on 06.06.25.
//

import UIKit
import ARKit

struct FretPosition {
    let string: Int     // 1 = hohe e-Saite, 6 = tiefe E-Saite
    let fret: Int
    let finger: Finger
    
    var jointName: HandSkeleton.JointName {
        switch finger {
        case .thumb: return .thumbTip
        case .index: return .indexFingerTip
        case .middle: return .middleFingerTip
        case .ring: return .ringFingerTip
        case .pinky: return .littleFingerTip
        }
    }
    
    var color: UIColor? {
        return fingerInfos[finger]?.color
    }
    
    var name: String {
        return fingerInfos[finger]?.name ?? "unknown"
    }
}
