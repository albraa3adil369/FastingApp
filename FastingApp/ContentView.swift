//
//  ContentView.swift
//  FastingApp
//
//  Created by Albraa Adil on 2/20/25.
//

import SwiftData
import SwiftUI

struct ContentView: View {
    
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    @AppStorage("selectedAppearance") private var selectedAppearance: Appearance = .auto
    @Environment(\.colorScheme) var systemColorScheme
    @StateObject private var sunriseSunsetManager = SunriseSunsetManager()
    @State private var currentDate = Date()
    
    var body: some View {
        TabView {
            FastView()
                .tabItem {
                    Image(systemName: "clock")
                    Text("Fast")
                }
            
            Text("Calendar Tab")
                .tabItem {
                    Image(systemName: "calendar")
                    Text("Calendar")
                }
            
            FastingInformations()
                .tabItem {
                    Image(systemName: "lightbulb.max.fill")
                    Text("Informations")
                }
            
            ProfileView()
                .tabItem {
                    Image(systemName: "person")
                    Text("Profile")
                }
        }
//        .preferredColorScheme(isDarkMode ? .dark : .light)
        .preferredColorScheme(computedColorScheme)
//        .tint(Color.yellow)
        // Update current time every minute.
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            currentDate = Date()
        }
    }
    
    private var computedColorScheme: ColorScheme? {
        switch selectedAppearance {
        case .light:
            isDarkMode = false
            return .light
        case .dark:
            isDarkMode = true
            return .dark
        case .system:
            return nil // Follow system setting
        case .auto:
            guard let sunrise = sunriseSunsetManager.sunrise,
                  let sunset = sunriseSunsetManager.sunset else {
                isDarkMode = false
                return .light // Fallback
            }
            isDarkMode = !currentDate.isDaytime(sunrise: sunrise, sunset: sunset)
            return currentDate.isDaytime(sunrise: sunrise, sunset: sunset) ? .light : .dark
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        return ContentView()
            .environment(\.managedObjectContext, context)
            .environmentObject(FastingManager(context: context))
            .environmentObject(PhotoStorage.shared)
    }
}
