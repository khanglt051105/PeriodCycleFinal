import SwiftUI
import SwiftData

struct CalendarView: View {
    @State private var selectedDate: Date = Date()
    // State to control the currently displayed month
    @State private var displayedMonth: Date = Date()
    
    // State to show/hide the year picker sheet
    @State private var showYearPicker = false
    
    // Define the valid date range
    private var dateRange: ClosedRange<Date> {
        let calendar = Calendar.current
        let start = calendar.date(from: DateComponents(year: 2000, month: 1))!
        let end = calendar.date(from: DateComponents(year: 2050, month: 12))!
        return start...end
    }

    var body: some View {
        ZStack {
            // Background Gradient
            LinearGradient(
                gradient: Gradient(colors: [Color(red: 0.95, green: 0.9, blue: 1.0), .white]),
                startPoint: .top, endPoint: .bottom
            ).ignoresSafeArea()
            
            VStack {
                // MARK: - Custom Navigation Bar
                HStack {
                    // Previous Month Button
                    Button(action: { changeMonth(by: -1) }) {
                        Image(systemName: "chevron.left")
                            .font(.headline)
                    }
                    .disabled(!canChangeMonth(by: -1)) // Disable if out of range

                    Spacer()
                    
                    // Button to open the year picker
                    Button(action: { showYearPicker = true }) {
                        Text(displayedMonth, formatter: monthYearFormatter)
                            .font(.headline).bold()
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                    
                    // Next Month Button
                    Button(action: { changeMonth(by: 1) }) {
                        Image(systemName: "chevron.right")
                            .font(.headline)
                    }
                    .disabled(!canChangeMonth(by: 1)) // Disable if out of range
                }
                .padding()
                
                // MARK: - Month Card
                MonthView(month: displayedMonth, selectedDate: $selectedDate)
                
                Spacer() // Pushes content to the top
            }
        }
        .sheet(isPresented: $showYearPicker) {
            // The Year Picker Sheet
            VStack {
                DatePicker("Select Month", selection: $displayedMonth, in: dateRange, displayedComponents: [.date])
                    .datePickerStyle(.graphical)
                Button("Done") { showYearPicker = false }
                    .buttonStyle(.borderedProminent)
            }
            .padding()
        }
    }
    
    // MARK: - Helper functions for navigation
    private func changeMonth(by amount: Int) {
        if let newMonth = Calendar.current.date(byAdding: .month, value: amount, to: displayedMonth) {
            displayedMonth = newMonth
        }
    }
    
    private func canChangeMonth(by amount: Int) -> Bool {
        if let newMonth = Calendar.current.date(byAdding: .month, value: amount, to: displayedMonth) {
            return dateRange.contains(newMonth)
        }
        return false
    }
    
    private var monthYearFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }
}


// MARK: - Reusable MonthView Component
private struct MonthView: View {
    let month: Date
    @Binding var selectedDate: Date
    
    @Query(sort: \CycleDay.date) private var loggedDays: [CycleDay]
    private let predictionService = PredictionService()
    
    @AppStorage("averageCycleLength") private var averageCycleLength: Int = 28
    @AppStorage("averagePeriodLength") private var averagePeriodLength: Int = 5
    
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)
    private let weekdays = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]

    var body: some View {
        VStack {
            HStack(spacing: 0) {
                ForEach(weekdays, id: \.self) { weekday in
                    Text(weekday)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 8)

            LazyVGrid(columns: columns, spacing: 15) {
                ForEach(generateDatesForMonth(), id: \.self) { date in
                    dayCell(for: date)
                }
            }
            .padding(.horizontal)
            
            Button(action: {}) {
                Text("Edit Dates")
                    .fontWeight(.semibold)
                Image(systemName: "pencil")
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
            .padding()

        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
        .padding(.horizontal)
    }

    @ViewBuilder
    private func dayCell(for date: Date) -> some View {
        let isCurrentMonth = Calendar.current.isDate(date, equalTo: month, toGranularity: .month)
        let isSelected = Calendar.current.isDate(date, inSameDayAs: selectedDate)
        let isToday = Calendar.current.isDate(date, inSameDayAs: Date())
        
        let showPrediction = predictionRange.contains(date)
               
               let prediction = predictionService.predict(
                   for: date,
                   basedOn: loggedDays,
                   cycleLength: averageCycleLength,
                   periodLength: averagePeriodLength
               )
               
               Text("\(dayOfMonth(from: date))")
                   .fontWeight(.medium)
                   .frame(width: 35, height: 35)
                   .foregroundColor(isSelected ? .white : (isCurrentMonth ? .primary : .secondary.opacity(0.5)))
                   .background(
                       ZStack {
                           if isSelected {
                               Circle().fill(Color.purple)
                           } else if showPrediction { // ✅ Only show color if within range
                               Circle().fill(cellBackgroundColor(for: prediction.phase))
                           }
                           
                           if isToday {
                               Circle().stroke(Color.purple, lineWidth: 2)
                           }
                       }
                   )
                   .onTapGesture {
                       selectedDate = date
                   }
           }
           
    private var predictionRange: ClosedRange<Date> {
            let calendar = Calendar.current
            let fourMonthsAgo = calendar.date(byAdding: .month, value: -4, to: Date())!
            let fourMonthsHence = calendar.date(byAdding: .month, value: 4, to: Date())!
            return fourMonthsAgo...fourMonthsHence
        }

    // MARK: - Helper Functions
    private func cellBackgroundColor(for phase: CyclePrediction.Phase) -> Color {
        switch phase {
        case .period:
            return .red.opacity(0.2)
        case .luteal:
            return .yellow.opacity(0.2)
        default:
            return .clear
        }
    }
    
    private func generateDatesForMonth() -> [Date] {
           let calendar = Calendar.current
           guard let monthInterval = calendar.dateInterval(of: .month, for: month),
                 let monthFirstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start)
           else { return [] }
           
           let firstDayOfWeek = monthFirstWeek.start
           var dates: [Date] = []
           
           // Create a 42-day grid (6 weeks)
           for dayOffset in 0..<42 {
               if let date = calendar.date(byAdding: .day, value: dayOffset, to: firstDayOfWeek) {
                   dates.append(date)
               }
           }
           return dates
       }
    
    private func dayOfMonth(from date: Date) -> Int {
        return Calendar.current.component(.day, from: date)
    }
}
