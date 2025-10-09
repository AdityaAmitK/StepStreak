//
//  MainTabView.swift
//  StepStreak
//
//  Created by Aditya Amit Kinjawadekar on 07/10/25.
//


import SwiftUI
import SwiftData

struct MainTabView: View {
    @Query private var userProfiles: [UserProfile]
    
    var userProfile: UserProfile? {
        userProfiles.first
    }
    
    var showHealthStats: Bool {
        !(userProfile?.hideHealthStats ?? false)
    }
    
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            if showHealthStats {
                NavigationStack {
                    WeightChartView()
                }
                .tabItem {
                    Label("Health", systemImage: "heart.fill")
                }
            }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
    }
}
