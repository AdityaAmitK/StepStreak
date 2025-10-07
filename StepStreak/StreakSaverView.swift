//
//  StreakSaverView.swift
//  StepStreak
//
//  Created by Aditya Amit Kinjawadekar on 06/10/25.
//


import SwiftUI

struct StreakSaverView: View {
    @Environment(\.dismiss) private var dismiss
    let availableSavers: Int
    let currentStreak: Int
    let onUse: () -> Void
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: "shield.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.green)
                        
                        Text("Streak Savers")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Protect your streak on busy days")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    
                    // Available Savers Card
                    VStack(spacing: 16) {
                        HStack {
                            Text("Available")
                                .font(.headline)
                            Spacer()
                            Text("\(availableSavers)")
                                .font(.system(size: 48, weight: .bold))
                                .foregroundColor(.green)
                        }
                        
                        Text("Earn 1 streak saver every 5 days")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    
                    // Current Streak
                    VStack(spacing: 8) {
                        Text("Current Streak")
                            .font(.headline)
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("\(currentStreak)")
                                .font(.system(size: 36, weight: .bold))
                            Text("days")
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    
                    // How It Works
                    VStack(alignment: .leading, spacing: 16) {
                        Text("How Streak Savers Work")
                            .font(.headline)
                        
                        FeatureRow(
                            icon: "shield.checkered",
                            title: "Automatic Protection",
                            description: "Use a streak saver to count any day as complete"
                        )
                        
                        FeatureRow(
                            icon: "star.fill",
                            title: "Earn More",
                            description: "Get 1 saver for every 5-day streak milestone"
                        )
                        
                        FeatureRow(
                            icon: "clock.fill",
                            title: "Use Wisely",
                            description: "Best saved for busy or sick days"
                        )
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    
                    // Use Button
                    Button {
                        onUse()
                        dismiss()
                    } label: {
                        HStack {
                            Image(systemName: "shield.lefthalf.filled")
                            Text("Use Streak Saver Today")
                        }
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            availableSavers > 0 ? 
                            Color.green : Color.gray
                        )
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(availableSavers == 0)
                    .padding(.horizontal)
                    
                    if availableSavers == 0 {
                        Text("No streak savers available. Keep your streak going to earn more!")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.green)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}