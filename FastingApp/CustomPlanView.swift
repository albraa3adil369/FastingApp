//
//  CustomPlanView.swift
//  FastingApp
//
//  Created by Albraa Adil on 2/23/25.
//

import SwiftData
import SwiftUI

struct CustomPlanView: View {
    
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var manager: FastingManager
    @State private var planName = ""
    @State private var fastingHours = ""
    @State private var fastingDescription = ""
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Plan Name", text: $planName)
                TextField("Plan Description", text: $fastingDescription, axis: .vertical)
                TextField("Fasting Hours", text: $fastingHours)
                    .keyboardType(.decimalPad)
            }
            .navigationTitle("New Custom Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let hours = Double(fastingHours) else { return }
                        manager.createCustomPlan(name: planName, hours: hours, description: fastingDescription)
                        dismiss()
                    }
                    .disabled(planName.isEmpty || Double(fastingHours) == nil)
                }
            }
        }
    }
}

struct CustomPlanView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        return CustomPlanView()
            .environment(\.managedObjectContext, context)
            .environmentObject(FastingManager(context: context))
    }
}
