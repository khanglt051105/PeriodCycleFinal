import SwiftUI

class PredictionService {
    
    // ✅ CORRECTED: The function now accepts cycleLength and periodLength as input parameters.
    func predict(for date: Date, basedOn loggedDays: [CycleDay], cycleLength: Int, periodLength: Int) -> CyclePrediction {
        
        // These variables now correctly use the values passed into the function.
        let averageCycleLength = cycleLength
        var averagePeriodLength = periodLength
        if averagePeriodLength == 0 { averagePeriodLength = 5 }
        
        guard averageCycleLength > 0,
              let lastPeriodStartDate = findLastPeriodStartDate(from: loggedDays) else {
            return CyclePrediction(phase: .luteal, color: .gray, cycleDay: 1, largeTitle: "Log your period to see predictions.", daysUntilNextPeriod: 0)
        }
        
        if date < lastPeriodStartDate {
            return CyclePrediction(phase: .luteal, color: .gray, cycleDay: 0, largeTitle: "No prediction available for past cycles.", daysUntilNextPeriod: 0)
        }
        
        let daysSinceLastPeriod = Calendar.current.dateComponents([.day], from: lastPeriodStartDate, to: date).day ?? 0
        let cycleDay = (daysSinceLastPeriod >= 0 ? daysSinceLastPeriod % averageCycleLength : 0) + 1
        
        let daysUntilNextPeriod = averageCycleLength - cycleDay

        if cycleDay >= 1 && cycleDay <= averagePeriodLength {
            return CyclePrediction(phase: .period, color: .red, cycleDay: cycleDay, largeTitle: "You are on your period.", daysUntilNextPeriod: daysUntilNextPeriod)
        } else if cycleDay >= 10 && cycleDay <= 15 {
            if cycleDay == 14 {
                return CyclePrediction(phase: .ovulation, color: .blue, cycleDay: cycleDay, largeTitle: "Predicted Ovulation Day", daysUntilNextPeriod: daysUntilNextPeriod)
            }
            return CyclePrediction(phase: .fertile, color: .green, cycleDay: cycleDay, largeTitle: "High chance of getting pregnant.", daysUntilNextPeriod: daysUntilNextPeriod)
        } else {
            return CyclePrediction(phase: .luteal, color: .orange, cycleDay: cycleDay, largeTitle: "You are in your Luteal Phase.", daysUntilNextPeriod: daysUntilNextPeriod)
        }
    }

    private func findLastPeriodStartDate(from loggedDays: [CycleDay]) -> Date? {
        let periodDays = loggedDays
            .filter { $0.periodFlow != .none && $0.periodFlow != .spotting }
            .sorted { $0.date > $1.date }
        
        return periodDays.first?.date
    }
}
