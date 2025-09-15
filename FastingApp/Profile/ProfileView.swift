//
//  ProfileView.swift
//  FastingApp
//
//  Created by Albraa Adil on 2/27/25.
//

import SwiftUI

struct ProfileRow: Identifiable {
    let id = UUID()
    let label: String
    let value: String
    let destination: AnyView
    let section: Int
}

struct ProfileView: View {
    
    @EnvironmentObject var fastingManager: FastingManager
    @EnvironmentObject var photoStorage: PhotoStorage
    
    @AppStorage("savedHeight") private var savedHeight: Int = 170
    @AppStorage("currentWeight") private var currentWeight: Double = 70
    @AppStorage("targetWeight") private var targetWeight: Double = 80
    @AppStorage("gender") private var gender: Gender = .male
    @AppStorage("measurementSystem") private var selectedSystem: MeasurementSys = .metricSys
    @AppStorage("savedName") private var savedName: String = "Name"
    @AppStorage("dob") private var dobInterval: Double = Date.now.timeIntervalSinceReferenceDate
    var dob: Date {
        Date(timeIntervalSinceReferenceDate: dobInterval)
    }
    
    @State private var isShowingSettings = false
    @State private var rows: [ProfileRow] = []
    
    // Group rows by their section
    private var groupedRows: [Int: [ProfileRow]] {
        Dictionary(grouping: rows, by: { $0.section })
    }
    
    // Get sorted section keys
    private var sections: [Int] {
        groupedRows.keys.sorted()
    }
    var nameInitials: String {
        let trimmedInput = savedName.trimmingCharacters(in: .whitespacesAndNewlines)
        let words = trimmedInput.split { $0.isWhitespace }
        
        guard !words.isEmpty else {
            return "UN"
        }
        
        if words.count == 1 {
            let prefix = words[0].prefix(2)
            return String(prefix).uppercased()
        } else {
            let first = words[0].prefix(1)
            let second = words[1].prefix(1)
            return String(first + second).uppercased()
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                //MARK: - Profile image section
//                    ProfilePicSectionView(name: "Albraa")
                
                List {
                    Section {
                        NavigationLink(destination: PersonalDetailsView()) {
                            HStack(spacing: 12) {
                                if let image = photoStorage.currentImage {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 60, height: 60)
                                        .clipShape(Circle())
                                } else {
//                                    Image(systemName: "person.crop.circle.fill")
//                                        .resizable()
//                                        .scaledToFit()
//                                        .foregroundColor(.gray)
//                                        .frame(width: 60, height: 60)
                                    ZStack {
                                        Circle()
                                            .fill(.gray)
                                        
                                        Text(nameInitials)
                                            .font(.system(size: 28))
                                            .fontWeight(.heavy)
                                            .foregroundStyle(.white)
                                    }
                                    .frame(width: 60, height: 60)
                                }
                                
                                VStack(alignment: .leading, spacing: -5) {
                                    Text(savedName)
                                        .font(.title2)
                                        .fontWeight(.semibold)
                                    
                                    Text("sss")
                                        .font(.subheadline)
                                        .fontWeight(.regular)
                                        .foregroundStyle(.gray)
                                        .lineLimit(1)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    
                    ForEach(sections, id: \.self) { section in
                        Section {
                            // Loop through rows in the current section
                            ForEach(groupedRows[section] ?? []) { row in
                                NavigationLink(destination: row.destination.environmentObject(fastingManager)) {
                                    ProfileSecRowView(label: row.label, value: row.value)
                                }
                            }
                        }
                    }
                }
            }
            .sheet(isPresented: $isShowingSettings) {
                SettingsView()
                    .ignoresSafeArea()
            }
            .navigationTitle("Profile")
            .background(.thinMaterial)
            .toolbar {
                
                ToolbarItem(placement: .confirmationAction) {
                    NavigationLink(destination: SettingsView()) {
                        Button("Settings", systemImage: "gear") {
    //                        isShowingSettings = true
                        }
                        .labelStyle(.iconOnly)
                    }
//                    Button("Settings", systemImage: "gear") {
////                        isShowingSettings = true
//                    }
//                    .labelStyle(.iconOnly)
                }
            }
        }
        .onAppear {
            setupRows()
        }
        .onChange(of: selectedSystem) { _ , _ in setupRows() }
        .onChange(of: savedHeight) { _, _ in setupRows() }
        .onChange(of: currentWeight) { _, _  in setupRows() }
        .onChange(of: targetWeight) { _ , _ in setupRows() }
        .onChange(of: gender) { _, _  in setupRows() }
        .onChange(of: dobInterval) { _, _  in setupRows() }
        .onChange(of: savedName) { _, _  in setupRows() }
    }
    
    private func setupRows() {
        rows = [
            ProfileRow(
                label: "Birthday",
                value: dob.formatted(date: .abbreviated, time: .omitted),
                destination: AnyView(BirthDatePickerView()),
                section: 0
            ),
            ProfileRow(
                label: "Gender",
                value: gender.displayName,
                destination: AnyView(GenderPickerView()),
                section: 0
            ),
            ProfileRow(
                label: "Measurement System",
                value: selectedSystem.displayName,
                destination: AnyView(MeasurementSystemPickerView()),
                section: 1
            ),
            ProfileRow(
                label: "Height",
                value: selectedSystem == .metricSys ? "\(savedHeight) cm" : savedHeight.feetInchesString,
                destination: AnyView(HeightPickerView()),
                section: 1
            ),
            ProfileRow(
                label: "Current Weight",
                value: selectedSystem == .metricSys ?
                String(format: "%.1f kg", currentWeight) :
                    String(format: "%.1f lbs", currentWeight.kgToLbs), //"\(Double(currentWeight))kg",
                destination: AnyView(WeightPickerView(weight: $currentWeight, title: "Current Weight")),
                section: 1
            ),
            ProfileRow(
                label: "Target Weight",
                value: selectedSystem == .metricSys ?
                String(format: "%.1f kg", targetWeight) :
                    String(format: "%.1f lbs", targetWeight.kgToLbs),
                destination: AnyView(WeightPickerView(weight: $targetWeight, title: "Target Weight")),
                section: 1
            ),
        ]
    }
}


struct ProfilePicSectionView: View {
    
    let imageUrl  = "https://inventoryapi.autopay-mcs.com\\Resources\\Temp\\20250227221721663956.png"
//    let imageUrl  = "https://credo.academy/credo-academy@3x.png"
    var name: String
    @State private var profileImage: UIImage?
    
    var body: some View {
        VStack {
            HStack(spacing: 12) {
//                ProfileImageView(url: imageUrl, size: 60)
//                .frame(width: 60)
                if let image = profileImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                } else {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(.gray)
                        .frame(width: 60, height: 60)
                }
                
                VStack(alignment: .leading, spacing: -5) {
                    Text(name)
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("sss")
                        .font(.subheadline)
                        .fontWeight(.regular)
                        .foregroundStyle(.gray)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
//            Divider()
            
//            NavigationLink {
//                
//            } label: {
//                ProfileSecRowView()
//            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
        .onAppear {
            profileImage = PhotoStorage.shared.loadImage()
        }
    }
}


struct ProfileSecRowView: View {
    var image: String = "star"
    var color: Color = .blue
    var label: String = "Label"
    var value: String = "body"
    
    var body: some View {
        HStack(spacing: 12) {
//            ZStack {
//                Rectangle()
//                    .fill(color)
//                    .frame(width: 35, height: 35)
//                    .clipShape(RoundedRectangle(cornerRadius: 8))
//                
//                Image(systemName: image)
//                    .resizable()
//                    .scaledToFit()
//                    .frame(width: 25, height: 25)
//                    .foregroundStyle(.white)
//                
//            }
            
            VStack(alignment: .leading) {
                Text(label)
                    .font(.headline)
                    .fontWeight(.regular)
                    .foregroundStyle(.gray)
                
                Text(value)
                    .font(.headline)
                    .fontWeight(.regular)
            }
            
            Spacer()
            
//            Image(systemName: "chevron.right")
//                .resizable()
//                .scaledToFill()
//                .frame(width: 8, height: 8)
//                .fontWeight(.semibold)
//                .foregroundStyle(.gray.opacity(0.5))
        }
//        .padding(.vertical, 1)
    }
}

//#Preview {
//    ProfileView()
//}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        return ProfileView()
            .environment(\.managedObjectContext, context)
            .environmentObject(FastingManager(context: context))
            .environmentObject(PhotoStorage.shared)
    }
}
