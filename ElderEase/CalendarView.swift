//
//  CalendarView.swift
//  ElderEase
//
//  Created by Auto-Agent on 11/30/25.
//

import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @ObservedObject private var storageManager = LocalStorageManager.shared
    
    @State private var currentMonth = Date()
    @State private var selectedDate: Date? = nil
    
    // Calendar Helpers
    private var calendar: Calendar { Calendar.current }
    
    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: currentMonth)
    }
    
    private func daysInMonth() -> [Date] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: currentMonth) else { return [] }
        let monthStart = monthInterval.start
        let monthEnd = monthInterval.end
        
        var days: [Date] = []
        var currentDate = monthStart
        while currentDate < monthEnd {
            days.append(currentDate)
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else { break }
            currentDate = nextDate
        }
        return days
    }
    
    private func firstWeekdayOffset() -> Int {
        guard let monthStart = calendar.dateInterval(of: .month, for: currentMonth)?.start else { return 0 }
        let weekday = calendar.component(.weekday, from: monthStart)
        return weekday - 1 // 1=Sun, we want 0-indexed where Sun=0
    }
    
    private func journalEntryFor(date: Date) -> JournalEntry? {
        storageManager.journalEntries.first { entry in
            calendar.isDate(entry.timestamp, inSameDayAs: date)
        }
    }
    
    var body: some View {
        ZStack {
            themeManager.backgroundColor.ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header
                HStack {
                     Button(action: {
                        withAnimation {
                            currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
                        }
                    }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(themeManager.buttonColor)
                            .padding()
                    }
                    
                    Text(monthYearString)
                        .font(themeManager.font(for: .title2).bold())
                        .foregroundColor(themeManager.textColor)
                    
                    Button(action: {
                        withAnimation {
                            currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
                        }
                    }) {
                        Image(systemName: "chevron.right")
                             .foregroundColor(themeManager.buttonColor)
                             .padding()
                    }
                }
                .padding(.top)
                
                // Days of Week Header
                HStack {
                    ForEach(["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"], id: \.self) { day in
                        Text(day)
                            .font(themeManager.font(for: .caption).bold())
                            .foregroundColor(themeManager.textColor.opacity(0.6))
                            .frame(maxWidth: .infinity)
                    }
                }
                
                // Calendar Grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 15) {
                    // Empty slots for offset
                    ForEach(0..<firstWeekdayOffset(), id: \.self) { _ in
                        Text("")
                            .frame(maxWidth: .infinity)
                    }
                    
                    // Days
                    ForEach(daysInMonth(), id: \.self) { date in
                        let entry = journalEntryFor(date: date)
                        let isSelected = selectedDate != nil && calendar.isDate(selectedDate!, inSameDayAs: date)
                        let isToday = calendar.isDateInToday(date)
                        
                        VStack(spacing: 4) {
                            Text("\(calendar.component(.day, from: date))")
                                .font(themeManager.font(for: .body))
                                .foregroundColor(isSelected ? .white : (isToday ? themeManager.buttonColor : themeManager.textColor))
                                .frame(width: 30, height: 30)
                                .background(isSelected ? themeManager.buttonColor : Color.clear)
                                .clipShape(Circle())
                                .overlay(
                                    Circle()
                                        .stroke(themeManager.buttonColor, lineWidth: isToday ? 2 : 0)
                                )
                            
                            // Dot if entry exists
                            if entry != nil {
                                Circle()
                                    .fill(isSelected ? .white : themeManager.buttonColor)
                                    .frame(width: 5, height: 5)
                            } else {
                                Circle()
                                    .fill(Color.clear)
                                    .frame(width: 5, height: 5)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedDate = date
                        }
                    }
                }
                .padding()
                .background(themeManager.cardColor)
                .cornerRadius(12)
                .padding(.horizontal)
                
                // Selected Date Detail / AI summary area (Placeholder)
                if let selected = selectedDate {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(formatDate(selected))
                            .font(themeManager.font(for: .headline))
                            .foregroundColor(themeManager.textColor)
                        
                        if let entry = journalEntryFor(date: selected) {
                            Text(entry.title.isEmpty ? "Untitled Entry" : entry.title)
                                .font(themeManager.font(for: .subheadline).bold())
                                .foregroundColor(themeManager.textColor)
                            
                            Text(entry.text)
                                .font(themeManager.font(for: .body))
                                .foregroundColor(themeManager.textColor.opacity(0.8))
                                .lineLimit(3)
                        } else {
                            Text("No journal entry for this day.")
                                .font(themeManager.font(for: .body))
                                .foregroundColor(themeManager.textColor.opacity(0.6))
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(themeManager.cardColor)
                    .cornerRadius(12)
                    .padding(.horizontal)
                    .transition(.opacity)
                }
                
                Spacer()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        return formatter.string(from: date)
    }
}

#Preview {
    CalendarView()
        .environmentObject(ThemeManager())
}
