//
//  ProfileImageView.swift
//  FastingApp
//
//  Created by Albraa Adil on 2/27/25.
//

import SwiftUI

struct ProfileImageView: View {
    
    var url: String
    var size: CGFloat
    
    var body: some View {
        AsyncImage(url: URL(string: url), transaction: Transaction(animation: .bouncy)){ phase in
            switch (phase) {
            case .success(let image):
                image.imageModifier(size: size)
//                    .transition(.move(edge: .trailing))
//                    .transition(.slide)
                    .transition(.scale)
            case .failure(_):
                Image(systemName: "ant.circle.fill").iconModifier(size: size)
            case .empty:
                Image(systemName: "photo.circle.fill").iconModifier(size: size)
            @unknown default:
                ProgressView()
            }
        }
//        .padding(10)
    }
}

extension Image {
    func iconModifier(size: CGFloat) -> some View {
        self
            .imageModifier(size: size)
//            .frame(maxWidth: 128)
            .foregroundColor(.blue)
            .opacity(0.5)
    }
    
    func imageModifier(size: CGFloat) -> some View {
        self
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
    }
}

#Preview {
    ProfileImageView(url: "https://inventoryapi.autopay-mcs.com\\Resources\\Temp\\20250227221721663956.png", size: 100)
}
