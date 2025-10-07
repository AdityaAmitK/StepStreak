//
//  StreakCard.swift
//  StepStreak
//
//  Created by Aditya Amit Kinjawadekar on 06/10/25.
//


import SwiftUI

struct StreakCard: View {
    let streak: Int
    let hasStreakSaver: Bool
    
    var body: some View {
        VStack(spacing: 15) {
            Text("🔥 CURRENT STREAK")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("\(streak)")
                .font(.system(size: 72, weight: .bold))
                .foregroundColor(.orange)
            
            Text(streak == 1 ? "day" : "days")
                .font(.title3)
                .foregroundColor(.secondary)
            
            if hasStreakSaver {
                HStack {
                    Image(systemName: "shield.fill")
                    Text("Streak Saver Available")
                }
                .font(.subheadline)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.green.opacity(0.2))
                .foregroundColor(.green)
                .cornerRadius(20)
            }
            
            if streak >= 5 && !hasStreakSaver {
                Text("Keep going! Earn a streak saver at 5 days")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [.orange.opacity(0.1), .red.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .shadow(radius: 5)
        .padding(.horizontal)
    }
}