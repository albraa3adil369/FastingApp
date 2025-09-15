//
//  FastingAppApp.swift
//  FastingApp
//
//  Created by Albraa Adil on 2/20/25.
//

import SwiftData
import CoreData
import SwiftUI

@main
struct FastingAppApp: App {
    
    let persistenceController = PersistenceController.shared
    
//    @AppStorage("isDarkMode") private var isDarkMode: Bool = false

    init() {
        // Set unselected tab item color
        UITabBar.appearance().unselectedItemTintColor = UIColor.lightGray
        print("Documents Directory: \(FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0])")
//        isDarkMode = true
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(FastingManager(context: persistenceController.container.viewContext))
                .environmentObject(PhotoStorage.shared)
        }
    }
}
