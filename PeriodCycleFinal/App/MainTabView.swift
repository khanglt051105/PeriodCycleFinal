//
//  MainTabView.swift
//  PeriodCycleFinal
//
//  Created by Tấn Khang Lâm on 8/20/25.
//


import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem {
                    Label("Today", systemImage: "sparkles")
                }
            
            CalendarView()
                .tabItem {
                    Label("Calendar", systemImage: "calendar")
                }
            
            Text("Insights")
                .tabItem {
                    Label("Insights", systemImage: "chart.bar.xaxis")
                }
        }
        // ✅ Add this modifier to change the tab bar color
        .accentColor(Color(red: 0.98, green: 0.3, blue: 0.45))
    }
}