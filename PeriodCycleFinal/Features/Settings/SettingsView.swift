import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    
    @AppStorage("averageCycleLength") private var averageCycleLength: Int = 28
    @AppStorage("averagePeriodLength") private var averagePeriodLength: Int = 5
    
    @State private var lastPeriodStartDate: Date = Date()
    
    var body: some View {
        NavigationView {
            Form {
                Section(
                    header: Text("Cycle Details"),
                    footer: Text("Please ensure this information is accurate. Updating these values will change all future predictions.")
                ) {
                    Stepper("Average cycle length: \(averageCycleLength) days", value: $averageCycleLength, in: 20...45)
                    Stepper("Average period length: \(averagePeriodLength) days", value: $averagePeriodLength, in: 2...10)
                  
                    DatePicker("Last Period Start Date", selection: $lastPeriodStartDate, in: ...Date(), displayedComponents: .date)

                    // ...
                }
                
                Section(header: Text("Data Management")) {
                    Button(action: exportData) {
                        Label("Export Cycle Data", systemImage: "square.and.arrow.up")
                    }
                }
                
                Section(header: Text("Account")) {
                    Button("Logout", role: .destructive) {}
                }
            }
            .navigationTitle("Settings")
            .onAppear(perform: loadLastPeriodDate)
            .onChange(of: lastPeriodStartDate, perform: saveNewPeriodDate)
        }
    }
    
    private func loadLastPeriodDate() {
        // ✅ FIX: Instead of comparing rawValues, we create a list of valid
        // period flow types and check if a day's flow is contained in that list.
        let periodFlows: [PeriodFlow] = [.spotting, .light, .medium, .heavy]
        
        let descriptor = FetchDescriptor<CycleDay>(
            predicate: #Predicate { day in
                periodFlows.contains(day.periodFlow)
            },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        
        if let lastDay = try? modelContext.fetch(descriptor).first {
            self.lastPeriodStartDate = lastDay.date
        }
    }
    
    private func saveNewPeriodDate(newDate: Date) {
        let newPeriodDay = CycleDay(date: newDate)
        newPeriodDay.periodFlow = .medium
        modelContext.insert(newPeriodDay)
    }
    
    private func exportData() {
        let fetchDescriptor = FetchDescriptor<CycleDay>(sortBy: [SortDescriptor(\.date)])
        guard let allDays = try? modelContext.fetch(fetchDescriptor) else { return }
        
        var exportString = "AuraCycle Data Export\nGenerated on: \(Date().formatted())\n\n"
        
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "yyyy-MM-dd"
        
        for day in allDays where day.periodFlow != .none || !day.symptoms.isEmpty {
            let dateString = dayFormatter.string(from: day.date)
            let flowString = "Flow: \(day.periodFlow.rawValue)"
            let symptomsString = "Symptoms: \(day.symptoms.map { $0.rawValue }.joined(separator: ", "))"
            exportString += "\(dateString) | \(flowString) | \(symptomsString)\n"
        }
        
        presentShareSheet(with: exportString)
    }
    
    private func presentShareSheet(with text: String) {
        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        
        let allScenes = UIApplication.shared.connectedScenes
        if let scene = allScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
            scene.windows.first?.rootViewController?.present(activityVC, animated: true, completion: nil)
        }
    }
}
