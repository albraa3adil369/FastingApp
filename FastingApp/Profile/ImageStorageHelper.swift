//
//  ImageStorageHelper.swift
//  FastingApp
//
//  Created by Albraa Adil on 3/2/25.
//

import SwiftUI

class PhotoStorage: ObservableObject {
    static let shared = PhotoStorage()
    @Published var currentImage: UIImage?
    private let filename = "userProfileImage.jpg"
    
    private var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }
    
    var filePath: URL {
        documentsDirectory.appendingPathComponent(filename)
    }
    
    init() {
        loadImage()  // Add this initializer
    }
    
    func saveImage(_ image: UIImage) -> Bool {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return false }
        
        do {
            try data.write(to: filePath)
            currentImage = image
            print("Image saved at: \(filePath.path)")
            return true
        } catch {
            print("Error saving image: \(error)")
            return false
        }
    }
    
    func loadImage() -> UIImage? {
        guard FileManager.default.fileExists(atPath: filePath.path) else {
            currentImage = nil
            return nil
        }
////        return UIImage(contentsOfFile: filePath.path)
//        let image = UIImage(contentsOfFile: filePath.path)
//        currentImage = image  // Update published property
//        return image
        do {
            let data = try Data(contentsOf: filePath)
            let image = UIImage(data: data)
            currentImage = image
            print("Loaded image from: \(filePath.path)")
            return image
        } catch {
            print("Load error: \(error.localizedDescription)")
            currentImage = nil
            return nil
        }
    }
    
    func deleteImage() -> Bool {
        guard FileManager.default.fileExists(atPath: filePath.path) else { return false }
        
        do {
            try FileManager.default.removeItem(at: filePath)
            currentImage = nil
            return true
        } catch {
            print("Error deleting image: \(error)")
            return false
        }
    }
}
