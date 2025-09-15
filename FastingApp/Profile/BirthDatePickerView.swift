//
//  BirthDatePickerView.swift
//  FastingApp
//
//  Created by Albraa Adil on 3/1/25.
//

import SwiftUI

struct BirthDatePickerView: View {
    
    @AppStorage("dob") private var dobInterval: Double = Date.now.timeIntervalSinceReferenceDate
    @State private var selectedDate = Date()
    @Environment(\.dismiss) private var dismiss
    let dateRange: ClosedRange<Date> = {
        let calendar = Calendar.current
        let startComponents = DateComponents(year: 1900, month: 1, day: 1)
        let endComponents = calendar.dateComponents(
            [.year, .month, .day, .hour, .minute, .second, .weekday],
            from: .now
        )//DateComponents(year: 2021, month: 12, day: 31, hour: 23, minute: 59, second: 59)
        return calendar.date(from:startComponents)!
            ...
            calendar.date(from:endComponents)!
    }()
    
    var body: some View {
        NavigationStack {
            DatePicker(selection: $selectedDate, in: dateRange, displayedComponents: [.date]) {}
            .labelsHidden()
            .datePickerStyle(.wheel)
            .navigationTitle("Your Birthday")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        dobInterval = selectedDate.timeIntervalSinceReferenceDate
                        dismiss()
                    }
                }
            }
            .onAppear {
                DispatchQueue.main.async {
                    selectedDate = Date(timeIntervalSinceReferenceDate: dobInterval)
                }
            }
        }
    }
}

#Preview {
    BirthDatePickerView()
}
