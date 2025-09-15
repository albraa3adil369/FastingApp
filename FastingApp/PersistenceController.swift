//
//  PersistenceController.swift
//  FastingApp
//
//  Created by Albraa Adil on 2/25/25.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController(inMemory: false) // Uses disk storage by default
//    static var preview = PersistenceController(inMemory: true) // Test data only
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "FastingDataModel")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
    }
    
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let context = controller.container.viewContext
        return controller
    }()
}
