//
//  EditHeightView.swift
//  FastingApp
//
//  Created by Albraa Adil on 2/28/25.
//

import SwiftUI

struct HeightPickerView: View {

    // AppStorage for automatic UserDefaults management
    @AppStorage("savedHeight") private var savedHeight: Int = 170 // Default value
    @AppStorage("measurementSystem") private var selectedSystem: MeasurementSys = .metricSys
    @State private var selectedHeight: Int = 170
    @State private var selectedFeet: Int = 5 // For imperial
    @State private var selectedInches: Int = 7 // For imperial

    private let metricHeightRange = 50...300 // cm
    private let imperialFeetRange = 0...9
    private let imperialInchesRange = 0..<12
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if selectedSystem == .metricSys {
                        // Metric picker
                        HStack {
                            Spacer()
                            Picker("Select Height", selection: $selectedHeight) {
                                ForEach(metricHeightRange, id: \.self) { height in
                                    Text("\(height)")
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(width: 100, height: 200)
                            Text("cm")
                            Spacer()
                        }
                    } else {
                        // Imperial pickers
                        HStack {
                            Spacer()
                            // Feet picker
                            Picker("Feet", selection: $selectedFeet) {
                                ForEach(imperialFeetRange, id: \.self) { feet in
                                    Text("\(feet)")
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(width: 80, height: 200)
                            Text("ft")
                            
                            // Inches picker
                            Picker("Inches", selection: $selectedInches) {
                                ForEach(imperialInchesRange, id: \.self) { inch in
                                    Text("\(inch)")
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(width: 80, height: 200)
                            Text("in")
                            Spacer()
                        }
                    }
                }
                
                Section {
                    // Display current saved height in the current system
                    HStack {
                        Text("Current Height:")
                        Spacer()
                        if selectedSystem == .metricSys {
                            Text("\(savedHeight) cm")
                        } else {
                            Text(savedHeight.feetInchesString)
                        }
                    }
                    .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Your Height")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveHeight()
                        dismiss()
                    }
                }
            }
            .onAppear {
                // Initialize state variables based on current system
                if selectedSystem == .metricSys {
                    selectedHeight = savedHeight
                } else {
                    let (feet, inches) = savedHeight.feetInches
                    selectedFeet = feet
                    selectedInches = inches
                }
            }
        }

        
//        NavigationStack {
//            Form {
//                Section {
//                    // Height picker
//                    HStack {
//                        Spacer()
//                        Picker("Select Height", selection: $selectedHeight) {
//                            ForEach(heightRange, id: \.self) { height in
//                                Text("\(height)")
//                            }
//                        }
//                        .pickerStyle(.wheel)
//                        .frame(width: 100, height: 200)
//                        
//                        Text("cm")
//                        Spacer()
//                    }
//                }
//                
//                Section {
//                    // Display current saved height
//                    HStack {
//                        Text("Current Height:")
//                        Spacer()
//                        Text("\(savedHeight) cm")
//                            .foregroundColor(.secondary)
//                    }
//                }
//            }
//            .navigationTitle("Your Height")
//            .navigationBarTitleDisplayMode(.inline)
//            .navigationBarBackButtonHidden(true)
//            .toolbar {
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") { dismiss() }
//                }
//                
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Save") {
//                        saveHeight()
//                        dismiss()
//                    }
//                }
//            }
//            .onAppear {
//                // Load saved height when view appears
//                selectedHeight = savedHeight
//            }
//        }
    }
    
    private func saveHeight() {
        if selectedSystem == .metricSys {
            savedHeight = selectedHeight
        } else {
            savedHeight = feetInchesToCm(feet: selectedFeet, inches: selectedInches)
        }
    }
    
    private func feetInchesToCm(feet: Int, inches: Int) -> Int {
        let totalInches = Double(feet * 12 + inches)
        return Int((totalInches * 2.54).rounded())
    }
}

// Helper extension to split weight into components
extension Int {
    var feetInches: (feet: Int, inches: Int) {
        let totalInches = (Double(self) / 2.54).rounded()
        return (Int(totalInches) / 12, Int(totalInches) % 12)
    }
    
    var feetInchesString: String {
        let totalInches = (Double(self) / 2.54).rounded()
        return "\(Int(totalInches) / 12)' \(Int(totalInches) % 12)\""
    }
}

#Preview {
    HeightPickerView()
}
