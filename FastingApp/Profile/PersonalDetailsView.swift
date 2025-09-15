//
//  PersonalDetailsView.swift
//  FastingApp
//
//  Created by Albraa Adil on 3/2/25.
//

import SwiftUI

struct PersonalDetailsView: View {
    
    @State private var selectedImage: UIImage?
    @State private var isShowingActionSheet = false
    @State private var isShowingImagePicker = false
    @State private var sourceType: UIImagePickerController.SourceType = .photoLibrary
    @AppStorage("savedName") private var savedName: String = "Name" // Default value
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    @State private var selectedName: String = ""
    var nameInitials: String {
        let trimmedInput = selectedName.trimmingCharacters(in: .whitespacesAndNewlines)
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
    @EnvironmentObject var photoStorage: PhotoStorage
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .center, spacing: 30) {
                //MARK: IMAGE
                ZStack {
                    // Updated image display with better handling
                    if let selectedImage = selectedImage {
                        Image(uiImage: selectedImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 200, height: 200)
                            .clipShape(Circle())
                    } else {
//                        Image(systemName: "person.crop.circle.fill")
//                            .resizable()
//                            .scaledToFit()
//                            .foregroundColor(.gray)
                        ZStack {
                            Circle()
                                .fill(.gray)
                            
                            Text(nameInitials)
                                .font(.system(size: 72))
                                .fontWeight(.heavy)
                                .foregroundStyle(.white)
                        }
                    }
                    
                    Circle()
                        .stroke(Color.blue, lineWidth: 8)
                        .frame(width: 200, height: 200)
                }
                .frame(width: 200, height: 200)
                .overlay(alignment: .bottomTrailing) {
                    //MARK: Edit Button
                    Button(action: {
                        isShowingActionSheet = true
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 60, height: 60)
                            Image(systemName: "pencil")
                                .foregroundColor(.white)
                                .font(.title)
                                .fontWeight(.bold)
                        }
                        .overlay(Circle().stroke(isDarkMode ? .black : .white,lineWidth: 8))
                    }
                    .padding(4) // Adjust this value to position the button
                }
                
                //MARK: Name Field
                Form {
                    Section("Your Name") {
                        TextField("Enter your name", text: $selectedName)
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 50)
            .onAppear(perform: {
                selectedName = savedName
                selectedImage = photoStorage.currentImage
            })
            .actionSheet(isPresented: $isShowingActionSheet) {
                ActionSheet(
                    title: Text("Change Profile Photo"),
                    buttons: actionSheetButtons()
                )
            }
            .sheet(isPresented: $isShowingImagePicker) {
                ImagePicker(sourceType: sourceType, selectedImage: $selectedImage)
                    .ignoresSafeArea()
            }
            .navigationTitle("Personal Details")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func saveChanges() {
        savedName = selectedName
        
        if let image = selectedImage {
            // Save new image
            if photoStorage.saveImage(image) {
                print("Image saved successfully")
            } else {
                print("Failed to save image")
            }
        } else {
            // Remove existing image if temporary is nil
            photoStorage.deleteImage()
        }
    }
    
    private func actionSheetButtons() -> [ActionSheet.Button] {
        var buttons: [ActionSheet.Button] = []
        
        if selectedImage != nil {
            buttons.append(.destructive(Text("Remove Current Photo")) {
                selectedImage = nil
            })
        }
        
        buttons.append(.default(Text("Take Photo")) {
            sourceType = .camera
            isShowingImagePicker = true
        })
        
        buttons.append(.default(Text("Choose from Library")) {
            sourceType = .photoLibrary
            isShowingImagePicker = true
        })
        
        buttons.append(.cancel())
        
        return buttons
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    var sourceType: UIImagePickerController.SourceType
    @Binding var selectedImage: UIImage?
    @Environment(\.presentationMode) private var presentationMode

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker

        init(parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.editedImage] as? UIImage {
                parent.selectedImage = image
            } else if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}


#Preview {
    PersonalDetailsView()
        .environmentObject(PhotoStorage.shared)
}
