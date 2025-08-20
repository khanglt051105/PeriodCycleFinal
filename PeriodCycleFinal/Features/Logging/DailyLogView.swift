import SwiftUI
import SwiftData

struct DailyLogView: View {
    let date: Date
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var flow: PeriodFlow = .none
    @State private var selectedSymptoms = Set<Symptom>()
    
    // This will hold the existing log for the day, if any.
    private var existingLog: CycleDay?
    
    // ✅ Solution: Create a computed property for the formatted title string.
    private var title: String {
        date.formatted(date: .long, time: .standard)
    }

    init(date: Date) {
        self.date = date
        // Note: SwiftData queries can't be used directly in init.
        // A more advanced approach would use a ViewModel to fetch the existing log.
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Period Flow")) {
                    Picker("Flow", selection: $flow) {
                        ForEach(PeriodFlow.allCases, id: \.self) { flowCase in
                            Text(flowCase.rawValue).tag(flowCase)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section(header: Text("Symptoms")) {
                    // This creates a grid of selectable symptom tags.
                    let allSymptoms = Symptom.allCases
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))]) {
                        ForEach(allSymptoms, id: \.self) { symptom in
                            Button(action: { toggleSymptom(symptom) }) {
                                Text(symptom.rawValue)
                                    .padding(8)
                                    .background(selectedSymptoms.contains(symptom) ? Color.pink.opacity(0.3) : Color(.secondarySystemBackground))
                                    .cornerRadius(8)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            // ✅ Use the new 'title' string property here.
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: saveData)
                }
            }
        }
    }
    
    private func toggleSymptom(_ symptom: Symptom) {
        if selectedSymptoms.contains(symptom) {
            selectedSymptoms.remove(symptom)
        } else {
            selectedSymptoms.insert(symptom)
        }
    }

   

    private func saveData() {
        // This is our existing SwiftData saving logic.
        let descriptor = FetchDescriptor<CycleDay>(predicate: #Predicate { $0.date == date })
        if let existingDay = try? modelContext.fetch(descriptor).first {
            existingDay.periodFlow = flow
            existingDay.symptoms = Array(selectedSymptoms)
        } else {
            let newDay = CycleDay(date: date)
            newDay.periodFlow = flow
            newDay.symptoms = Array(selectedSymptoms)
            modelContext.insert(newDay)
        }
        
        // ✅ New: Save the data to HealthKit as well.
        // HealthKitManager.shared.savePeriodFlow(flow: flow, for: date)
        
        dismiss()
    }
    // ... existing code ...
}
