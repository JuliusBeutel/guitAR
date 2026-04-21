//
//  FingerInfo.swift
//  guitAR
//
//  Created by Julius Beutel on 06.06.25.
//

import UIKit

struct FingerInfo {
    let index: Int
    let name: String
    let color: UIColor?
}

let fingerInfos: [Finger: FingerInfo] = [
    .thumb: FingerInfo(index: 0, name: "thumb", color: nil),
    .index: FingerInfo(index: 1, name: "index", color: UIColor(hex: "#8DB1FF")),
    .middle: FingerInfo(index: 2, name: "middle", color: UIColor(hex: "#A1D1C5")),
    .ring: FingerInfo(index: 3, name: "ring", color: UIColor(hex: "#B292FF")),
    .pinky: FingerInfo(index: 4, name: "little", color: UIColor(hex: "#FFDAC5"))
]
