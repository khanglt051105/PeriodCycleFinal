import SwiftUI
import SwiftData

struct TodayView: View {
    private let today = Date()
    
    @Query(sort: \CycleDay.date) private var loggedDays: [CycleDay]
    private let predictionService = PredictionService()
    
    // Make sure these @AppStorage properties are here to read the settings
    @AppStorage("averageCycleLength") private var averageCycleLength: Int = 28
    @AppStorage("averagePeriodLength") private var averagePeriodLength: Int = 5
    
    private let backgroundColor = Color(red: 1.0, green: 0.96, blue: 0.97)
    private let primaryPink = Color(red: 0.98, green: 0.3, blue: 0.45)
    private let darkPink = Color(red: 0.9, green: 0.2, blue: 0.35)

    var body: some View {
        // ✅ CORRECTED: The function call now includes cycleLength and periodLength
        let prediction = predictionService.predict(
            for: today,
            basedOn: loggedDays,
            cycleLength: averageCycleLength,
            periodLength: averagePeriodLength
        )

        ZStack {
            // MARK: - Background
            backgroundColor.ignoresSafeArea()
            
            FlowerDecoration()

            HStack(alignment: .top, spacing: 0) {
                // MARK: - Main Content (Left Side)
                VStack(spacing: 25) {
                    Text("Cycle Diary")
                        .font(.largeTitle).bold()
                        .foregroundColor(primaryPink)

                    // Main Info Circle
                    ZStack {
                        Circle()
                            .fill(LinearGradient(colors: [primaryPink, darkPink], startPoint: .top, endPoint: .bottom))
                            .shadow(color: primaryPink.opacity(0.3), radius: 10, y: 5)
                        
                        VStack(spacing: 5) {
                            Text("Period started on \(today, formatter: DateFormatter.shortDate)")
                                .font(.caption)
                            
                            Text("\(prediction.daysUntilNextPeriod) days left")
                                .font(.system(size: 36, weight: .bold))
                                .padding(.vertical, 2)
                            
                            Text("Chance of pregnancy")
                                .font(.caption)
                                .padding(.top, 4)
                            
                            Text("Very Low")
                                .font(.caption).bold()
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(darkPink)
                                .clipShape(Capsule())
                        }
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    }
                    .frame(width: 250, height: 250)

                    Button(action: {}) {
                        Text("Period has ended")
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding()
                            .background(primaryPink)
                            .clipShape(Capsule())
                            .shadow(color: primaryPink.opacity(0.4), radius: 8, y: 4)
                    }

                    // Bottom info cards
                    HStack(spacing: 15) {
                        InfoCard(iconName: "tshirt", text: "Hygiene")
                        InfoCard(iconName: "fork.knife", text: "Nutrition")
                        InfoCard(iconName: "figure.walk", text: "Exercise")
                    }
                    .padding(.top)
                }
                .padding(.horizontal)

                Spacer()

                // MARK: - Cycle Day Bar (Right Side)
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 8) {
                        ForEach(1...averageCycleLength, id: \.self) { day in
                            Text("\(day)")
                                .font(.caption).bold()
                                .foregroundColor(day == prediction.cycleDay ? .white : .secondary)
                                .frame(width: 32, height: 32)
                                .background(day == prediction.cycleDay ? primaryPink : Color.white.opacity(0.8))
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.05), radius: 2)
                        }
                    }
                    .padding(.vertical)
                }
                .frame(width: 45)
                .padding(.trailing, 4)
            }
        }
    }
}


// These subviews remain the same
private struct InfoCard: View {
    let iconName: String
    let text: String
    
    var body: some View {
        VStack {
            Image(systemName: iconName)
                .font(.title2)
                .foregroundColor(Color(red: 0.98, green: 0.3, blue: 0.45))
            
            Text(text)
                .font(.caption)
                .fontWeight(.semibold)
        }
        .padding()
        .frame(width: 90, height: 90)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .pink.opacity(0.1), radius: 5, y: 5)
    }
}

private struct FlowerDecoration: View {
    var body: some View {
        ZStack {
            Image(systemName: "camera.macro")
                .font(.system(size: 60))
                .foregroundColor(.pink.opacity(0.15))
                .rotationEffect(.degrees(-30))
                .position(x: 50, y: 150)
            
            Image(systemName: "camera.macro")
                .font(.system(size: 40))
                .foregroundColor(.pink.opacity(0.15))
                .rotationEffect(.degrees(20))
                .position(x: 350, y: 300)
                
            Image(systemName: "camera.macro")
                .font(.system(size: 50))
                .foregroundColor(.pink.opacity(0.15))
                .rotationEffect(.degrees(10))
                .position(x: 80, y: 550)
        }
    }
}

extension DateFormatter {
    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter
    }()
}
