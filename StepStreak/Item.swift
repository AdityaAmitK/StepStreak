//
//  Item.swift
//  StepStreak
//
//  Created by Aditya Amit Kinjawadekar on 06/10/25.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
