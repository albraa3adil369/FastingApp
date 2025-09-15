//
//  FastingManager.swift
//  FastingApp
//
//  Created by Albraa Adil on 2/20/25.
//

import Foundation
import UIKit
import SwiftData
import CoreData
import SwiftUI

enum FastingState: String {
    case notStarted
    case fasting
//    case feeding
}

class FastingManager: ObservableObject {
    @Published private(set) var fastingState: FastingState = .notStarted
    @Published private(set) var fastingPlan: FastingPlan// = .test
    @Published private(set) var startTime: Date {
        didSet {
            updateEndTime()
        }
    }
    @Published private(set) var endTime: Date
    
    var fastingTime: Double {
        return fastingPlan.fastingPeriod * 3600
    }
    var elapsedTime: Double {
        guard fastingState != .notStarted else { return 0 }
        return max(Date().timeIntervalSince(startTime), 0) // Ensure never negative
    }
    var progress: Double {
        let rawProgress = elapsedTime / fastingTime
        let cappedProgress = min(rawProgress, 1.0)
        return (cappedProgress * 100).rounded() / 100
    }
    
    var elapsed: Bool {
        Date() >= endTime
    }
    
    // MARK: - SwiftData Context
    private let context: NSManagedObjectContext
    
    
    init(context: NSManagedObjectContext) {
        self.context = context
        // Ensure that all default plans exist.
        FastingPlan.addDefaultPlansIfNeeded(in: context)
        
        let defaultPlan = FastingPlan.defaultPlan(for: .advanced3, in: context)
        self.fastingPlan = defaultPlan
        
        // Initialize with temporary values first
        let calendar = Calendar.current
        let components = DateComponents(hour: 20)
        let scheduledTime = calendar.nextDate(after: .now, matching: components, matchingPolicy: .nextTime)!
        startTime = scheduledTime
        endTime = scheduledTime.addingTimeInterval(defaultPlan.fastingPeriod * 3600)
        
        loadState()
        setupNotifications()
    }
    
    private func setupNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(appWillResignActive), name: UIApplication.willResignActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(appDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
    }
    
    private func updateEndTime() {
        endTime = startTime.addingTimeInterval(fastingTime)
//        saveState()
    }
    
    func toggleFastingState() {
        if fastingState == .fasting {
            fastingState = .notStarted
            startTime = Date() // Reset to current time
        } else {
            fastingState = .fasting
            startTime = Date() // Start fresh from now
        }
        updateEndTime()
    }
    
    // MARK: - State Persistence
    private func saveState() {
        UserDefaults.standard.set(startTime, forKey: "startTime")
        UserDefaults.standard.set(fastingState.rawValue, forKey: "fastingState")
        UserDefaults.standard.set(fastingPlan.id.uuidString, forKey: "fastingPlan")
        
        // Save SwiftData context
        do {
            try context.save()
        } catch {
            print("Error saving context: \(error)")
        }
    }
    
    private func loadState() {
        // Load fasting state
        if let fastingStateRaw = UserDefaults.standard.string(forKey: "fastingState"),
           let state = FastingState(rawValue: fastingStateRaw) {
            fastingState = state
        }
        
        // Load start time
        if let savedStartTime = UserDefaults.standard.object(forKey: "startTime") as? Date {
            if fastingState == .fasting {
                startTime = savedStartTime
            }
        }
        
        // Load fasting plan
        if let savedPlanID = UserDefaults.standard.string(forKey: "fastingPlan"),
           let uuid = UUID(uuidString: savedPlanID) {
            let request: NSFetchRequest<FastingPlan> = FastingPlan.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", uuid as CVarArg)
            
            do {
                if let plan = try context.fetch(request).first {
                    fastingPlan = plan
                }
            } catch {
                print("Error fetching plan: \(error)")
            }
        }

        
        // Update end time after loading all properties
        updateEndTime()
    }
    
    @objc private func appWillResignActive() {
        saveState()
    }
    
    @objc private func appDidBecomeActive() {
        // Ensures UI updates with current time
        self.objectWillChange.send()
    }
    
    func setFastingPlan(plan: FastingPlan) {
        fastingPlan = plan
        updateEndTime()
    }
    
    func createCustomPlan(name: String, hours: Double, description: String = "") {
        let newPlan = FastingPlan(context: context)
        newPlan.id = UUID()
        newPlan.displayName = name
        newPlan.planDescription = description
        newPlan.fastingPeriod = hours
        newPlan.isCustom = true
        newPlan.creationDate = Date()
        setFastingPlan(plan: newPlan)
        saveState()
    }

}
