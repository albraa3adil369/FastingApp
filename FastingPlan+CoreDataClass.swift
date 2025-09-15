//
//  FastingPlan+CoreDataClass.swift
//  FastingApp
//
//  Created by Albraa Adil on 2/25/25.
//
//

import Foundation
import CoreData

@objc(FastingPlan)
public class FastingPlan: NSManagedObject {
    // Keep static properties
//    static var defaultPlans: [FastingPlan] {
//        [beginner, intermediate, advanced, test]
//    }
//    static var defaultPlansNames: [String] {
//        ["13:11 Intermittent", "16:8 Intermittent", "18:6 Intermittent", "0.1:23.9 Test"]
////        defaultPlans.map { plan in
////            plan.displayName
////        }
//    }
    
//    static var beginner: FastingPlan {
//        createPlan(name: "13:11 Intermittent", hours: 13)
//    }
//    
//    static var intermediate: FastingPlan {
//        createPlan(name: "16:8 Intermittent", hours: 16)
//    }
//    
//    static var advanced: FastingPlan {
//        createPlan(name: "18:6 Intermittent", hours: 18)
//    }
//    
//    static var test: FastingPlan {
//        createPlan(name: "0.1:23.9 Test", hours: 0.1)
//    }
    
    
    private static func createPlan(name: String, hours: Double) -> FastingPlan {
        let plan = FastingPlan(context: PersistenceController.shared.container.viewContext)
        plan.id = UUID()
        plan.displayName = name
        plan.fastingPeriod = hours
        plan.isCustom = false
        plan.creationDate = Date()
        return plan
    }
}

enum FastingPlanType: String, CaseIterable {
    case beginner, intermediate, advanced, advanced2, advanced3, test

    var displayName: String {
        switch self {
        case .beginner:
            return "13:11 Intermittent"
        case .intermediate:
            return "16:8 Intermittent"
        case .advanced:
            return "18:6 Intermittent"
        case .test:
            return "0.1:23.9 Test"
        case .advanced2:
            return "20:4 Intermittent"
        case .advanced3:
            return "36 hrs fast"
        }
    }
    
    var defaultFastingPeriod: Double {
        switch self {
        case .beginner:
            return 13
        case .intermediate:
            return 16
        case .advanced:
            return 18
        case .test:
            return 0.1
        case .advanced2:
            return 20
        case .advanced3:
            return 36
        }
    }
}
