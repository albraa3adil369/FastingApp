//
//  WeightPickerView.swift
//  FastingApp
//
//  Created by Albraa Adil on 2/28/25.
//

import SwiftUI

struct WeightPickerView: View {
    
//    @AppStorage("currentWeight") private var savedCurrentWeight: Double = 70.0
    @Binding var weight: Double  // Changed to generic binding
    @AppStorage("measurementSystem") private var selectedSystem: MeasurementSys = .metricSys
    let title: String // Changed to generic binding
    
    // Metric state
    @State private var selectedKgWhole: Int = 70
    @State private var selectedKgTenths: Int = 0
    private let kgWholeRange = 40...300
    private let tenthsRange = 0...9

    
    // Range configurations
    private let integerRange = 40...300  // kg range
    private let decimalRange = 0...9     // tenths of a kg
    
    // Imperial state variables
    @State private var selectedLbWhole: Int = 150
    @State private var selectedLbTenths: Int = 0
    private let lbWholeRange = 80...660
    
    @Environment(\.dismiss) private var dismiss
    
    init(weight: Binding<Double>, title: String) {
        self._weight = weight
        self.title = title
        
//        let components = weight.wrappedValue.components
//        self._selectedInteger = State(initialValue: components.integer)
//        self._selectedDecimal = State(initialValue: components.decimal)
        
        // Get current system from UserDefaults
        let currentSystem = UserDefaults.standard.string(forKey: "measurementSystem") ?? MeasurementSys.metricSys.rawValue
        let system = MeasurementSys(rawValue: currentSystem) ?? .metricSys
        
        if system == .metricSys {
            let components = weight.wrappedValue.components
            _selectedKgWhole = State(initialValue: components.whole)
            _selectedKgTenths = State(initialValue: components.tenths)
        } else {
            let lbValue = weight.wrappedValue * 2.20462
            _selectedLbWhole = State(initialValue: Int(lbValue))
            _selectedLbTenths = State(initialValue: Int((lbValue.truncatingRemainder(dividingBy: 1)) * 10))
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if selectedSystem == .metricSys {
                        metricPicker
                    } else {
                        imperialPicker
                    }
                }
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    saveWeight()
                    dismiss()
                }
            }
        }
        .onAppear {
            updateState()
        }

        
//        NavigationStack {
//            Form {
//                Section {
//                    HStack(spacing: 0) {
//                        Spacer()
//                        Picker("Integer", selection: $selectedInteger) {
//                            ForEach(integerRange, id: \.self) { value in
//                                Text("\(value)").tag(value)
//                            }
//                        }
//                        .pickerStyle(.wheel)
//                        .frame(width: 120, height: 150)
//                        
//                        Text(".")
//                        
//                        Picker("Decimal", selection: $selectedDecimal) {
//                            ForEach(decimalRange, id: \.self) { value in
//                                Text("\(value)").tag(value)
//                            }
//                        }
//                        .pickerStyle(.wheel)
//                        .frame(width: 100, height: 150)
//                        
//                        Text("kg")
//                            .font(.title3)
//                            .padding(.leading, 8)
//                        Spacer()
//                    }
//                }
//            }
//        }
//        .navigationTitle(title)
//        .navigationBarTitleDisplayMode(.inline)
//        .navigationBarBackButtonHidden()
//        .toolbar {
//            ToolbarItem(placement: .cancellationAction) {
//                Button("Cancel") { dismiss() }
//            }
//            
//            ToolbarItem(placement: .confirmationAction) {
//                Button("Save") {
//                    weight = Double(selectedInteger) + Double(selectedDecimal)/10
//                    dismiss()
//                }
//            }
//        }
    }
    
    private var metricPicker: some View {
        HStack(spacing: 0) {
            Spacer()
            Picker("kg", selection: $selectedKgWhole) {
                ForEach(kgWholeRange, id: \.self) { value in
                    Text("\(value)")
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 120, height: 150)
            
            Text(".")
            
            Picker("tenths", selection: $selectedKgTenths) {
                ForEach(tenthsRange, id: \.self) { value in
                    Text("\(value)")
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 100, height: 150)
            
            Text("kg")
                .font(.title3)
                .padding(.leading, 8)
            Spacer()
        }
    }
    
    private var imperialPicker: some View {
        HStack(spacing: 0) {
            Spacer()
            Picker("lbs", selection: $selectedLbWhole) {
                ForEach(lbWholeRange, id: \.self) { value in
                    Text("\(value)")
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 120, height: 150)
            
            Text(".")
            
            Picker("tenths", selection: $selectedLbTenths) {
                ForEach(tenthsRange, id: \.self) { value in
                    Text("\(value)")
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 100, height: 150)
            
            Text("lbs")
                .font(.title3)
                .padding(.leading, 8)
            Spacer()
        }
    }
    
    private func saveWeight() {
        if selectedSystem == .metricSys {
            weight = Double(selectedKgWhole) + Double(selectedKgTenths)/10
        } else {
            let pounds = Double(selectedLbWhole) + Double(selectedLbTenths)/10
            weight = pounds / 2.20462
        }
    }
    
    private func updateState() {
        if selectedSystem == .metricSys {
            let components = weight.components
            selectedKgWhole = components.whole
            selectedKgTenths = components.tenths
        } else {
            let pounds = weight * 2.20462
            selectedLbWhole = Int(pounds)
            selectedLbTenths = Int((pounds - Double(selectedLbWhole)) * 10)
        }
    }

}

// Helper extension to split weight into components
extension Double {
//    var components: (integer: Int, decimal: Int) {
//        let integer = Int(self)
//        let decimal = Int((self - Double(integer)) * 10)
//        return (integer, decimal)
//    }
    var components: (whole: Int, tenths: Int) {
        let whole = Int(self)
        let tenths = Int((self - Double(whole)) * 10)
        return (whole, tenths)
    }
    
    var kgToLbs: Double {
        return self * 2.20462
    }
}

#Preview {
    WeightPickerView(weight: .constant(70.0), title: "Set weight")
}
