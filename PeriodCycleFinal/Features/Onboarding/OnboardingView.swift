//
//  OnboardingView.swift
//  AuraCycle
//
//  Created by Tấn Khang Lâm on 8/18/25.
//

import SwiftUI
import SwiftData

struct OnboardingView: View {
    // Access the SwiftData model context to save data.
    @Environment(\.modelContext) private var modelContext

        @State private var lastPeriodStartDate = Date()
        @State private var averageCycleLength = 28
        // ✅ Add state for the average period length
        @State private var averagePeriodLength = 5
        
        @State private var showHealthKitAlert = false
    // This closure is called when the user finishes.
    var onComplete: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("Welcome to AuraCycle ✨")
                .font(.largeTitle).bold()
                .multilineTextAlignment(.center)
            
            Text("Let's get started by setting up your cycle.")
                .font(.headline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            VStack(alignment: .leading, spacing: 8) {
                // ✅ Add helpful info about normal cycles
                Text("A typical cycle is 21-35 days, and a period is 2-7 days. Enter what's most common for you.")
                
                // ✅ Add a data accuracy disclaimer
                Text("Please ensure this information is accurate for the best predictions.")
            }
            .font(.caption)
            .foregroundColor(.secondary)
            .padding(.horizontal)
            
            Spacer()
        
            // Date picker for the last period start date.
            DatePicker("First day of your last period", selection: $lastPeriodStartDate, displayedComponents: .date)
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(10)

            // Stepper for average cycle length.
            Stepper("Average cycle length: \(averageCycleLength) days", value: $averageCycleLength, in: 20...45)
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(10)

            Spacer()

            Button(action: setupInitialCycle) {
                Text("Get Started")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.pink)
                    .cornerRadius(12)
            }
            /*
            Button(action: requestHealthKitAccess) {
                        Text("Connect to Apple Health")
                            .font(.headline)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(12)
                    }
             */
                    Button(action: setupInitialCycle) {
                        Text("Get Started")
                            .font(.headline)
                            // ... button styling ...
                    }
        }
        .padding()
            .alert("HealthKit Permission", isPresented: $showHealthKitAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("HealthKit access was either denied or is unavailable. You can grant access later in the Settings app.")
            }
    }

    private func setupInitialCycle() {
        // Here, you would save the user's settings.
        // For simplicity, we are just creating the first period entry.
        let firstDay = CycleDay(date: lastPeriodStartDate)
        firstDay.periodFlow = .medium // Assume medium flow to start.
        modelContext.insert(firstDay)
        
        // Save user settings (avgCycleLength) to UserDefaults or a separate SwiftData model.
        UserDefaults.standard.set(averageCycleLength, forKey: "averageCycleLength")

        // Call the completion handler to dismiss the onboarding view.
        onComplete()
    }
    /*
    private func requestHealthKitAccess() {
        HealthKitManager.shared.requestAuthorization { success, error in
            if !success {
                // Show an alert if permission is denied.
                showHealthKitAlert = true
            }
        }
    }
     */
}
