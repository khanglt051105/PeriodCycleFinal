//
//  DayPickerView.swift
//  AuraCycle
//
//  Created by Tấn Khang Lâm on 8/19/25.
//


import SwiftUI

struct DayPickerView: View {
    // This binding allows the selected date to be shared with the parent view.
    @Binding var selectedDate: Date
    
    // We'll show a range of dates, e.g., 60 days in the past and future.
    // ... inside DayPickerView.swift

    // ✅ We'll show a range of dates from 60 days ago to 60 days in the future.
    private let dateRange: [Date] = (0..<121).map { dayOffset in
        let secondsInDay = 86400
        // The offset now starts from -60 (60 days ago)
        return Date(timeIntervalSinceNow: TimeInterval((dayOffset - 60) * secondsInDay))
    }

    // ... the rest of the file is the same

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(dateRange, id: \.self) { date in
                        DayCell(date: date, isSelected: isSameDay(date, selectedDate))
                            .id(date) // Assign an ID to each cell for scrolling
                            .onTapGesture {
                                withAnimation {
                                    selectedDate = date
                                }
                            }
                    }
                }
                .padding(.horizontal)
            }
            .onAppear {
                // When the view appears, scroll to today's date.
                proxy.scrollTo(startOfDay(for: Date()), anchor: .center)
            }
            .onChange(of: selectedDate) {
                // When the selected date changes, scroll to it.
                withAnimation {
                    proxy.scrollTo(startOfDay(for: selectedDate), anchor: .center)
                }
            }
        }
        .frame(height: 70) // Give the scroll view a fixed height.
    }
    
    // Helper function to check if two dates are the same day.
    private func isSameDay(_ date1: Date, _ date2: Date) -> Bool {
        return Calendar.current.isDate(date1, inSameDayAs: date2)
    }
    
    // Helper to get the start of a given day for consistent ID matching.
    private func startOfDay(for date: Date) -> Date {
        return Calendar.current.startOfDay(for: date)
    }
}

// A private subview for displaying a single day in the picker.
private struct DayCell: View {
    let date: Date
    let isSelected: Bool
    
    private var dayOfWeek: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "E" // e.g., "M" for Monday
        return formatter.string(from: date)
    }
    
    private var dayOfMonth: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d" // e.g., "19"
        return formatter.string(from: date)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Text(dayOfWeek.prefix(1))
                .font(.caption)
                .fontWeight(.bold)
            
            Text(dayOfMonth)
                .font(.headline)
                .fontWeight(isSelected ? .heavy : .regular)
        }
        .foregroundStyle(isSelected ? .white : .primary)
        .padding(8)
        .frame(width: 45, height: 65)
        .background(isSelected ? Color.pink.cornerRadius(12) : Color.clear.cornerRadius(12))
    }
}
