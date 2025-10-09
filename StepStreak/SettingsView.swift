//
//  SettingsView.swift
//  StepStreak
//
//  Created by Aditya Amit Kinjawadekar on 07/10/25.
//


import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var userProfiles: [UserProfile]
    @Query private var dailyRecords: [DailyRecord]
    @Query private var weightEntries: [WeightEntry]
    
    @State private var showingDeleteAlert = false
    @State private var showingExportSuccess = false
    @State private var goalStepsText = ""
    @State private var exportURL: URL?
    
    var userProfile: UserProfile? {
        userProfiles.first
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // Goal Settings
                Section {
                    HStack {
                        Text("Step Goal")
                        Spacer()
                        TextField("10000", text: $goalStepsText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                            .submitLabel(.done)
                            .onSubmit {
                                hideKeyboard()
                            }
                            .onAppear {
                                goalStepsText = "\(userProfile?.currentGoalSteps ?? 10000)"
                            }
                            .onChange(of: goalStepsText) { oldValue, newValue in
                                if let steps = Int(newValue), steps > 0 {
                                    userProfile?.currentGoalSteps = steps
                                    try? modelContext.save()
                                }
                            }
                    }
                    
                    Text("Changes will only affect current and future streaks")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } header: {
                    Text("Goals")
                }
                
                // Health Stats Visibility
                Section {
                    Toggle("Show Health Stats Tab", isOn: Binding(
                        get: { !(userProfile?.hideHealthStats ?? false) },
                        set: { newValue in
                            userProfile?.hideHealthStats = !newValue
                            try? modelContext.save()
                        }
                    ))
                } header: {
                    Text("Display")
                } footer: {
                    Text("Hide the Health Stats tab from navigation")
                }
                
                // Data Management
                Section {
                    Button {
                        hideKeyboard()
                        exportData()
                    } label: {
                        Label("Export Data", systemImage: "square.and.arrow.up")
                    }
                    
                    Button(role: .destructive) {
                        hideKeyboard()
                        showingDeleteAlert = true
                    } label: {
                        Label("Delete All Data", systemImage: "trash")
                    }
                } header: {
                    Text("Data Management")
                } footer: {
                    Text("Export your data to CSV or delete everything")
                }
                
            }
            .scrollDismissesKeyboard(.immediately)
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        hideKeyboard()
                    }
                }
            }
            .alert("Delete All Data?", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    deleteAllData()
                }
            } message: {
                Text("This will permanently delete all your step records, weight entries, and settings. This cannot be undone.")
            }
            .alert("Export Successful", isPresented: $showingExportSuccess) {
                Button("OK") { }
                if let url = exportURL {
                    Button("Share") {
                        shareFile(url: url)
                    }
                }
            } message: {
                Text("Your data has been exported successfully.")
            }
        }
    }
    
    // MARK: - Data Management Functions
    
    func exportData() {
        var csvText = "Date,Steps,Goal,Streak Saver Used\n"
        
        for record in dailyRecords.sorted(by: { $0.date < $1.date }) {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd"
            let dateStr = dateFormatter.string(from: record.date)
            
            csvText += "\(dateStr),\(record.steps),\(record.goalSteps),\(record.streakSaverUsed)\n"
        }
        
        // Weight data
        if !weightEntries.isEmpty {
            csvText += "\n\nDate,Weight (kg)\n"
            for entry in weightEntries.sorted(by: { $0.date < $1.date }) {
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "yyyy-MM-dd"
                let dateStr = dateFormatter.string(from: entry.date)
                
                csvText += "\(dateStr),\(entry.weight)\n"
            }
        }
        
        // Save to file
        let fileName = "StepStreak_Export_\(Date().timeIntervalSince1970).csv"
        let path = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        
        do {
            try csvText.write(to: path, atomically: true, encoding: .utf8)
            exportURL = path
            showingExportSuccess = true
        } catch {
            print("Error exporting data: \(error)")
        }
    }
    
    func shareFile(url: URL) {
        hideKeyboard()
        let activityVC = UIActivityViewController(
            activityItems: [url],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
    
    
    func deleteAllData() {
        // Delete all records
        for record in dailyRecords {
            modelContext.delete(record)
        }
        
        // Delete all weight entries
        for entry in weightEntries {
            modelContext.delete(entry)
        }
        
        // Reset profile
        if let profile = userProfile {
            profile.totalStreakSavers = 0
            profile.currentGoalSteps = 10000
            profile.lastStreakMilestoneRewarded = nil
        }
        
        try? modelContext.save()
    }
    
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}