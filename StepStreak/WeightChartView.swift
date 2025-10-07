//
//  WeightChartView.swift
//  StepStreak
//
//  Created by Aditya Amit Kinjawadekar on 06/10/25.
//


import SwiftUI
import SwiftData
import Charts

struct WeightChartView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WeightEntry.date) private var weightEntries: [WeightEntry]
    @Query private var userProfiles: [UserProfile]
    
    @State private var showingAddWeight = false
    @State private var showingHeightInput = false
    @State private var newWeight = ""
    @State private var newHeight = ""
    
    var userProfile: UserProfile? {
        userProfiles.first
    }
    
    var currentBMI: Double? {
        guard let height = userProfile?.height,
              let lastWeight = weightEntries.last?.weight else {
            return nil
        }
        return BMIHelper.calculate(weight: lastWeight, height: height)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Height Card
                heightCard
                
                // Current BMI Card
                if let bmi = currentBMI {
                    bmiCard(bmi: bmi)
                }
                
                // Weight Chart
                if !weightEntries.isEmpty, userProfile != nil {
                    weightChartSection
                }
                
                // BMI Chart
                if !weightEntries.isEmpty, userProfile != nil {
                    bmiChartSection
                }
                
                // Weight History List
                if !weightEntries.isEmpty {
                    weightHistorySection
                }
            }
            .padding()
        }
        .navigationTitle("Weight Tracker")
        .toolbar {
            Button {
                showingAddWeight = true
            } label: {
                Image(systemName: "plus")
            }
        }
        .sheet(isPresented: $showingAddWeight) {
            addWeightSheet
        }
        .sheet(isPresented: $showingHeightInput) {
            addHeightSheet
        }
    }
    
    // MARK: - Height Card
    
    var heightCard: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "ruler")
                    .font(.title2)
                Text("Height")
                    .font(.headline)
                Spacer()
                if userProfile != nil {
                    Button("Edit") {
                        newHeight = String(
                            format: "%.0f",
                            userProfile?.height ?? 0
                        )
                        showingHeightInput = true
                    }
                    .font(.subheadline)
                }
            }
            
            if let height = userProfile?.height {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(height, specifier: "%.0f")")
                        .font(.system(size: 36, weight: .bold))
                    Text("cm")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
            } else {
                Button {
                    showingHeightInput = true
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add Your Height")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .foregroundColor(.blue)
                    .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 3)
    }
    
    // MARK: - BMI Card
    
    func bmiCard(bmi: Double) -> some View {
        let category = BMIHelper.category(bmi: bmi)
        
        return VStack(spacing: 16) {
            Text("Current BMI")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(alignment: .top, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(bmi, specifier: "%.1f")")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(category.color)
                    }
                    
                    HStack {
                        Circle()
                            .fill(category.color)
                            .frame(width: 12, height: 12)
                        Text(category.label)
                            .font(.title3)
                            .fontWeight(.semibold)
                    }
                    
                    Text(category.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 12) {
                    bmiIndicator(
                        label: "Underweight",
                        color: .blue,
                        isActive: category == .underweight
                    )
                    bmiIndicator(
                        label: "Normal",
                        color: .green,
                        isActive: category == .normal
                    )
                    bmiIndicator(
                        label: "Overweight",
                        color: .orange,
                        isActive: category == .overweight
                    )
                    bmiIndicator(
                        label: "Obese",
                        color: .red,
                        isActive: category == .obese
                    )
                }
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [
                    category.color.opacity(0.1),
                    category.color.opacity(0.05)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(radius: 3)
    }
    
    func bmiIndicator(label: String, color: Color, isActive: Bool) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundColor(isActive ? color : .secondary)
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .opacity(isActive ? 1 : 0.3)
        }
    }
    
    // MARK: - Weight Chart
    
    var weightChartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weight Trend")
                .font(.headline)
            
            Chart(weightEntries) { entry in
                LineMark(
                    x: .value("Date", entry.date),
                    y: .value("Weight", entry.weight)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .lineStyle(StrokeStyle(lineWidth: 3))
                
                AreaMark(
                    x: .value("Date", entry.date),
                    y: .value("Weight", entry.weight)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue.opacity(0.3), .purple.opacity(0.1)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                
                PointMark(
                    x: .value("Date", entry.date),
                    y: .value("Weight", entry.weight)
                )
                .foregroundStyle(.blue)
            }
            .frame(height: 200)
            .chartYAxis {
                AxisMarks(position: .leading)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 3)
    }
    
    // MARK: - BMI Chart
    
    var bmiChartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("BMI Trend")
                .font(.headline)
            
            Chart(weightEntries) { entry in
                let bmi = BMIHelper.calculate(
                    weight: entry.weight,
                    height: userProfile?.height ?? 170
                )
                let category = BMIHelper.category(bmi: bmi)
                
                LineMark(
                    x: .value("Date", entry.date),
                    y: .value("BMI", bmi)
                )
                .foregroundStyle(category.color)
                .lineStyle(StrokeStyle(lineWidth: 3))
                
                PointMark(
                    x: .value("Date", entry.date),
                    y: .value("BMI", bmi)
                )
                .foregroundStyle(category.color)
                .symbolSize(60)
            }
            .frame(height: 200)
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .chartYScale(domain: 15...35)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 3)
    }
    
    // MARK: - Weight History
    
    var weightHistorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("History")
                .font(.headline)
                .padding(.horizontal)
            
            ForEach(weightEntries.reversed()) { entry in
                let bmi = userProfile != nil ? BMIHelper.calculate(
                    weight: entry.weight,
                    height: userProfile!.height
                ) : nil
                let category = bmi.map { BMIHelper.category(bmi: $0) }
                
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(entry.date, style: .date)
                            .font(.subheadline)
                        if let bmi = bmi, let category = category {
                            HStack(spacing: 4) {
                                Circle()
                                    .fill(category.color)
                                    .frame(width: 6, height: 6)
                                Text("BMI: \(bmi, specifier: "%.1f")")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    Text("\(entry.weight, specifier: "%.1f") kg")
                        .font(.headline)
                        .foregroundColor(category?.color ?? .primary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
            .padding(.horizontal)
        }
    }
    
    // MARK: - Add Weight Sheet
    
    var addWeightSheet: some View {
        NavigationStack {
            Form {
                Section("Weight") {
                    HStack {
                        TextField("Enter weight", text: $newWeight)
                            .keyboardType(.decimalPad)
                        Text("kg")
                            .foregroundColor(.secondary)
                    }
                }
                
                if userProfile == nil {
                    Section {
                        Button {
                            showingAddWeight = false
                            showingHeightInput = true
                        } label: {
                            Label(
                                "Add height to calculate BMI",
                                systemImage: "ruler"
                            )
                        }
                    }
                }
            }
            .navigationTitle("Add Weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        showingAddWeight = false
                        newWeight = ""
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveWeight()
                    }
                    .disabled(newWeight.isEmpty)
                }
            }
        }
    }
    
    // MARK: - Add Height Sheet
    
    var addHeightSheet: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        TextField("Enter height", text: $newHeight)
                            .keyboardType(.decimalPad)
                        Text("cm")
                            .foregroundColor(.secondary)
                    }
                } header: {
                    Text("Height")
                } footer: {
                    Text("Your height is used to calculate BMI")
                }
            }
            .navigationTitle(
                userProfile == nil ? "Add Height" : "Update Height"
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        showingHeightInput = false
                        newHeight = ""
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveHeight()
                    }
                    .disabled(newHeight.isEmpty)
                }
            }
        }
    }
    
    // MARK: - Save Functions
    
    func saveWeight() {
        guard let weight = Double(newWeight) else { return }
        
        let entry = WeightEntry(date: Date(), weight: weight)
        modelContext.insert(entry)
        try? modelContext.save()
        
        showingAddWeight = false
        newWeight = ""
    }
    
    func saveHeight() {
        guard let height = Double(newHeight) else { return }
        
        if let profile = userProfile {
            profile.height = height
        } else {
            let profile = UserProfile(height: height)
            modelContext.insert(profile)
        }
        
        try? modelContext.save()
        
        showingHeightInput = false
        newHeight = ""
    }
}
