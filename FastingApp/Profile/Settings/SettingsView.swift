//
//  SettingsView.swift
//  FastingApp
//
//  Created by Albraa Adil on 3/6/25.
//

import SwiftUI

enum Appearance: String, CaseIterable {
    case light, dark, auto, system
    
    var colorScheme: ColorScheme? {
        switch self {
        case .light: return .light
        case .dark: return .dark
        case .system, .auto: return nil
        }
    }
}

struct SettingsView: View {
    
    @Environment(\.presentationMode) var presentationMode
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    @AppStorage("selectedAppearance") private var selectedAppearance: Appearance = .system
    @Environment(\.colorScheme) var systemColorScheme
    @StateObject private var sunriseSunsetManager = SunriseSunsetManager()
    @State private var currentDate = Date()
    
    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    //MARK: SECTION 1
                    GroupBox(
                        label:
                            SettingsLabelView(labelTex: "Fasting App", labelImage: "info.circle"))
                        {
                            Divider().padding(.vertical, 4)
                            
                            HStack(alignment: .center, spacing: 10) {
                                Image(systemName: "clock")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 80, height: 80)
                                    .padding(4)
                                    .background(.blue)
                                    .cornerRadius(9)
                                
                                
                                Text("App description goes here...")
                                    .font(.footnote)
                                Spacer()
                            }
                        }
                    //MARK: SECTION 2
                    GroupBox(label: SettingsLabelView(labelTex: "Customization", labelImage: "paintbrush")) {
                        Divider().padding(.vertical, 4)

                        Picker(selection: $selectedAppearance) {
                            Text("Light Theme").tag(Appearance.light)
                            Text("Dark Theme").tag(Appearance.dark)
                            Text("Sunrise / Sunset").tag(Appearance.auto)
                            Text("System default").tag(Appearance.system)
                        } label: {
                            Text("Theme".uppercased())
                                .fontWeight(.bold)
                                .foregroundColor(Color.secondary)
                        }
                        .pickerStyle(.navigationLink)
                        .foregroundStyle(.primary)
                        .padding()
                        .background(
                            Color(UIColor.tertiarySystemBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        )
                    }
                    
//                    GroupBox(label: SettingsLabelView(labelTex: "Customization", labelImage: "paintbrush")) {
//                        Divider().padding(.vertical, 4)
//                        
////                        Text("If you wish, you can restart the application by toggle the the switch in this box. that way it starts the onboarding process and and you will see the welcome screen again.")
////                            .padding(.vertical, 8)
////                            .frame(minHeight: 60)
////                            .layoutPriority(1)
////                            .font(.footnote)
////                            .multilineTextAlignment(.leading)
//                        
//                        Toggle(isOn: $isDarkMode) {
////                            if isOnboarding {
////                                Text("Restarted".uppercased())
////                                    .fontWeight(.bold)
////                                    .foregroundColor(.green)
////                            } else {
//                                Text("Dark Theme".uppercased())
//                                    .fontWeight(.bold)
//                                    .foregroundColor(Color.secondary)
////                                EmptyView()
////                            }
//                        }
//                        .padding()
//                        .background(
//                            Color(UIColor.tertiarySystemBackground)
//                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
//                        )
//                    }
                    
                    //MARK: SECTION 3
                    GroupBox(label: SettingsLabelView(labelTex: "Application", labelImage: "apps.iphone")) {
                        
                        SettingsRowView(name: "Developer", content: "PAF")
                        
//                        SettingsRowView(name: "Designer", content: "Albraa Adil")
                        
                        SettingsRowView(name: "Compatibility", content: "ios 17")
                        
                        SettingsRowView(name: "Website", linkLabel: "fastingapp.com", linkDestination: "google.com")
                        
                        SettingsRowView(name: "Twitter", linkLabel: "@fasting_app", linkDestination: "twitter.com/albraa_3adil")
                        
//                        SettingsRowView(name: "SwifiUI", content: "2.0")
                        
                        SettingsRowView(name: "Version", content: "1.1.0")
                    }
                    
                    
                }//vstack
                .navigationBarTitle(Text("Settings"), displayMode: .large)
//                .navigationBarItems(
//                    trailing:
//                        Button(action: {
//                            presentationMode.wrappedValue.dismiss()
//                        }, label: {
//                            Image(systemName: "xmark")
//                        })
//                )
                .padding()
            }//scrollView
        }
//        .preferredColorScheme(computedColorScheme)
        .onChange(of: selectedAppearance) { _, newValue in
            print(newValue)
            if newValue == .auto {
                sunriseSunsetManager.checkLocationPermission()
            }
        }
        // If the permission is not granted while "Sunrise / Sunset" is selected, revert the selection.
        .onReceive(sunriseSunsetManager.$locationPermissionGranted) { granted in
            if !granted && selectedAppearance == .auto {
                selectedAppearance = .system
            }
        }
    }
}

struct SettingsLabelView: View {
    
    var labelTex: String
    var labelImage: String
    
    var body: some View {
        HStack {
            Text(labelTex.uppercased()).fontWeight(.bold)
            Spacer()
            Image(systemName: labelImage)
        }
    }
}

struct SettingsRowView: View {
    
    //MARK: PROPERTIES
    var name: String
    var content: String? = nil
    var linkLabel: String? = nil
    var linkDestination: String? = nil
    
    //MARK: BODY
    var body: some View {
        VStack {
            Divider().padding(.vertical, 4)
            
            HStack{
                Text(name).foregroundColor(.gray)
                
                Spacer()
                
                if (content != nil){
                    Text(content!)
                }else if (linkLabel != nil && linkDestination != nil) {
                    Link(linkLabel!, destination: URL(string: "https://\(linkDestination!)")!)
                    Image(systemName: "arrow.up.right.square").foregroundColor(.pink)
                }else{
                    EmptyView()
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
