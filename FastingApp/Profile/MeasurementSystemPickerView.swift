//
//  MeasurementSystemPickerView.swift
//  FastingApp
//
//  Created by Albraa Adil on 2/28/25.
//

import SwiftUI

enum MeasurementSys: String, CaseIterable {
    case metricSys = "metricSys"
    case imperialSys = "imperialSys"
    
    var displayName: String {
        switch self {
        case .metricSys: return "Metric (kg/cm)"
        case .imperialSys: return "Imperial (lbs/in)"
        }
    }
}

struct MeasurementSystemPickerView: View {
    
    @AppStorage("measurementSystem") private var selectedSystem: MeasurementSys = .metricSys
    @State private var tempSelection: MeasurementSys = .metricSys
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("", selection: $tempSelection) {
                        ForEach(MeasurementSys.allCases, id: \.self) { system in
                            Text(system.displayName)
                                .tag(system)
                        }
                    }
                    .pickerStyle(.palette)
                }
            }
            .navigationTitle("Measurement System")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveSystem()
                        dismiss()
                    }
                }
            }
            .onAppear {
                DispatchQueue.main.async { // Dispatch to next run loop
                    tempSelection = selectedSystem
//                    print("MeasurementSystemPickerView - onAppear (delayed) - tempSelection:", tempSelection)
                }
            }
        }
    }
    
    private func saveSystem() {
        // Save to AppStorage/UserDefaults
        selectedSystem = tempSelection
    }
}

#Preview {
    MeasurementSystemPickerView()
}
