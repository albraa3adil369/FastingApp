//
//  GenderPickerView.swift
//  FastingApp
//
//  Created by Albraa Adil on 3/1/25.
//

import SwiftUI

enum Gender: String, CaseIterable {
    case male = "male"
    case female = "female"
    case nonBinary = "nonBinary"
    case notToSay = "notToSay"
    
    var displayName: String {
        switch self {
        case .male:
            return "Male"
        case .female:
            return "Female"
        case .nonBinary:
            return "Non-binary"
        case .notToSay:
            return "Prefer not to say"
        }
    }
    
    var symbol: String {
        switch self {
        case .male:
            return "maleIcon"
        case .female:
            return "femaleIcon"
        case .nonBinary:
            return "transgenderIcon"
        case .notToSay:
            return "blockIcon"
        }
    }
}

struct GenderPickerView: View {
    
    @AppStorage("gender") private var savedGender: Gender = .male
    @State private var selectedGender: Gender = .male
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            LazyVGrid(columns: columns) {
                ForEach(Gender.allCases, id: \.self) { gender in
                    VStack {
                        Image(gender.symbol)
                            .padding(.vertical, 4)
                        Text(gender.displayName)
                            .font(.title2)
                            .fontWeight(.semibold)
                            .multilineTextAlignment(.center)
                    }
                        .frame(width: 150, height: 150)
                        .padding(10)
    //                    .foregroundStyle(selectedGender == gender ? .white : .primary)
                        .foregroundStyle(.white)
                        .bold(selectedGender == gender)
                        .background {
                            ZStack {
    //                            if selectedGender == gender {
                                    RoundedRectangle(cornerRadius: 12)
                                    .foregroundStyle(selectedGender == gender ? (Color.accentColor) : .secondary)
                                    .frame(width: 150, height: 150)
    //                            }
                            }
                        }
                        .onTapGesture {
                            selectedGender = gender
                        }
                }
            }
            .navigationTitle("Your Gender")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        savedGender = selectedGender
                        dismiss()
                    }
                }
            }
            .onAppear {
                DispatchQueue.main.async {
                    selectedGender = savedGender
                }
            }
        }
    }
}

#Preview {
    GenderPickerView()
}
