//
//  BMIHelper.swift
//  StepStreak
//
//  Created by Aditya Amit Kinjawadekar on 06/10/25.
//


import SwiftUI

struct BMIHelper {
    static func calculate(weight: Double, height: Double) -> Double {
        // BMI = weight(kg) / (height(m))^2
        let heightInMeters = height / 100
        return weight / (heightInMeters * heightInMeters)
    }
    
    static func category(bmi: Double) -> BMICategory {
        switch bmi {
        case ..<18.5:
            return .underweight
        case 18.5..<25:
            return .normal
        case 25..<30:
            return .overweight
        default:
            return .obese
        }
    }
}

enum BMICategory {
    case underweight
    case normal
    case overweight
    case obese
    
    var color: Color {
        switch self {
        case .underweight:
            return .blue
        case .normal:
            return .green
        case .overweight:
            return .orange
        case .obese:
            return .red
        }
    }
    
    var label: String {
        switch self {
        case .underweight:
            return "Underweight"
        case .normal:
            return "Normal"
        case .overweight:
            return "Overweight"
        case .obese:
            return "Obese"
        }
    }
    
    var description: String {
        switch self {
        case .underweight:
            return "BMI < 18.5"
        case .normal:
            return "BMI 18.5-24.9"
        case .overweight:
            return "BMI 25-29.9"
        case .obese:
            return "BMI ≥ 30"
        }
    }
}