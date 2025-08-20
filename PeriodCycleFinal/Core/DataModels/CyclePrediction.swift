//
//  CyclePrediction.swift
//  AuraCycle
//
//  Created by Tấn Khang Lâm on 8/19/25.
//


import SwiftUI

struct CyclePrediction {
    enum Phase: String {
        case period = "Period"
        case fertile = "Fertile Window"
        case ovulation = "Ovulation"
        case luteal = "Luteal Phase"
        
    }
    
    let phase: Phase
    let color: Color
    let cycleDay: Int
    let largeTitle: String
    
    let daysUntilNextPeriod: Int
}
