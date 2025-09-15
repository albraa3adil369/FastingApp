//
//  FastView.swift
//  FastingApp
//
//  Created by Albraa Adil on 2/23/25.
//

import SwiftData
import CoreData
import SwiftUI

struct FastView: View {
    
    @State private var showingCustomPlanSheet = false
    @EnvironmentObject var fastingManager: FastingManager
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false

    @Environment(\.managedObjectContext) private var context
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \FastingPlan.creationDate, ascending: true)],
        animation: .default)
    private var allPlans: FetchedResults<FastingPlan>
    
    var customPlans: [FastingPlan] {
        allPlans.filter { $0.isCustom }
    }
    var defaultPlans: [FastingPlan] {
        return allPlans.filter { !($0.isCustom) }
    }

    
    var title: String {
        switch fastingManager.fastingState {
        case .notStarted:
            return "Let's get started!"
        case .fasting:
            return "You are now fasting"
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                //MARK: - Background
//                Color(#colorLiteral(red: 0.05265536159, green: 0.00917240791, blue: 0.08764453977, alpha: 1))
//                    .ignoresSafeArea()
//                Rectangle()
//                    .fill(.background.secondary)
//                    .ignoresSafeArea()
                
                content
            }
//            .background(.thinMaterial, ignoresSafeAreaEdges: .all)
        }
    }
    
    var content: some View {
        ZStack {
            VStack(spacing: 40) {
                //MARK: - Title
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Color(#colorLiteral(red: 0, green: 0.4376661479, blue: 1, alpha: 1)))
                
                //MARK: - Fastin Plan
                Menu {
                    
                    // Custom Plans Section
                    if !allPlans.isEmpty {
                        Section("Recommended Plans") {
                            ForEach(defaultPlans) { plan in
                                Button {
                                    fastingManager.setFastingPlan(plan: plan)
                                } label: {
                                    HStack {
                                        Text(plan.displayName)
                                        if fastingManager.fastingPlan.id.uuidString == plan.id.uuidString {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        }
                        
                        Section("Custom Plans") {
                            ForEach(customPlans) { plan in
                                Button {
                                    fastingManager.setFastingPlan(plan: plan)
                                } label: {
                                    HStack {
                                        Text(plan.displayName)
                                        if fastingManager.fastingPlan.id.uuidString == plan.id.uuidString {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        }
                    }
                    
                    // Add Custom Plan
                    Section {
                        Button {
                            showingCustomPlanSheet = true
                        } label: {
                            Label("Create Custom Plan", systemImage: "plus")
                        }
                    }
                } label: {
                    HStack {
                        Text(fastingManager.fastingPlan.displayName)
                        Image(systemName: "chevron.down")
                    }
                }

                
                Spacer()
            }
            .padding()
            
            VStack(spacing: 40) {
                //MARK: - Progress Ring
                ProgressRing()
                    .environmentObject(fastingManager)
                
                HStack(spacing: 60) {
                    //MARK: - Start Time
                    VStack(spacing: 5) {
                        Text(fastingManager.fastingState == .notStarted ? "Start" : "Started")
                            .opacity(0.7)
                        
                        Text(fastingManager.startTime, format: .dateTime.weekday().hour().minute().second())
                            .fontWeight(.bold)
                    }
                    
                    //MARK: - End Time
                    VStack(spacing: 5) {
                        Text(fastingManager.fastingState == .notStarted ? "End" : "Ends")
                            .opacity(0.7)
                        
                        Text(fastingManager.endTime, format: .dateTime.weekday().hour().minute().second())
                            .fontWeight(.bold)
                    }
                }
                
                //MARK: - Button
                Button {
                    fastingManager.toggleFastingState()
                } label: {
                    Text(fastingManager.fastingState == .fasting ? "End fast" : "Start fasting")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 8)
                        .background(.thinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                }
            }
            .padding()
        }
//        .foregroundStyle(.white)
        .sheet(isPresented: $showingCustomPlanSheet) {
            CustomPlanView()
                .environmentObject(fastingManager)
        }
    }
}

struct FastView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        return FastView()
            .environment(\.managedObjectContext, context)
            .environmentObject(FastingManager(context: context))
    }
}
