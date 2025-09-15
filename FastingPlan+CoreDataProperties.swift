//
//  FastingPlan+CoreDataProperties.swift
//  FastingApp
//
//  Created by Albraa Adil on 2/25/25.
//
//

import Foundation
import CoreData


extension FastingPlan {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<FastingPlan> {
        return NSFetchRequest<FastingPlan>(entityName: "FastingPlan")
    }

    @NSManaged public var id: UUID
    @NSManaged public var displayName: String
    @NSManaged public var planDescription: String
    @NSManaged public var fastingPeriod: Double
    @NSManaged public var isCustom: Bool
    @NSManaged public var creationDate: Date?

}

extension FastingPlan : Identifiable {

}

extension FastingPlan {
    /// Returns the default plan for the given type. If it doesn’t exist, it creates it.
    static func defaultPlan(for type: FastingPlanType, in context: NSManagedObjectContext) -> FastingPlan {
        let request: NSFetchRequest<FastingPlan> = FastingPlan.fetchRequest()
        request.predicate = NSPredicate(format: "displayName == %@", type.displayName)
        request.fetchLimit = 1
        
        if let existingPlan = (try? context.fetch(request))?.first {
            return existingPlan
        } else {
            let newPlan = FastingPlan(context: context)
            newPlan.id = UUID()
            newPlan.displayName = type.displayName
            newPlan.fastingPeriod = type.defaultFastingPeriod
            newPlan.isCustom = false
            newPlan.creationDate = Date()
            
            do {
                try context.save()
            } catch {
                print("Error saving default plan: \(error)")
            }
            return newPlan
        }
    }
    
    /// Ensures that all default fasting plans (beginner, intermediate, advanced, test) exist.
    static func addDefaultPlansIfNeeded(in context: NSManagedObjectContext) {
        for type in FastingPlanType.allCases {
            _ = FastingPlan.defaultPlan(for: type, in: context)
        }
    }
}

