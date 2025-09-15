//
//  FastInfoSectionView.swift
//  FastingApp
//
//  Created by Albraa Adil on 3/6/25.
//

import SwiftUI

struct InfoRow: Identifiable {
    let id = UUID()
    let title: String
    let headline: String
    let heroImage: String
    let color: Color
    let likeState: LikeState
    var sections: [FastInfoSection] = []
}

struct FastInfoSectionView: View {
    
    @State var section: InfoSectionRow
    
    @EnvironmentObject var fastingManager: FastingManager
//    let rows: [InfoRow]
    
    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .center, spacing: 20) {
                    //MARK: - HERO IMAGE
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(section.color)
                        
                        Image(systemName: section.image)
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(.white)
                            .padding(25)
                    }
                    .frame(width: .infinity, height: 150)
                    
                    LazyVStack(spacing: 12) {
                        ForEach(section.infos, id: \.id) { row in
                            NavigationLink(destination: FastInfoDetailView(info: row).environmentObject(fastingManager)) {
//                                InfoSectionRowView(image: row.image, color: row.color, label: row.label)
                                InfoRowView(image: "FastInfoPreview", label: row.title)
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
            .navigationTitle(section.label)
            .background(.thinMaterial)
        }
    }
}

struct InfoRowView: View {
    var image: String = "star"
    var label: String = "FastInfoPreview"
    
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false
    
    var body: some View {
        HStack(spacing: 12) {
//            ZStack {
//                RoundedRectangle(cornerRadius: 8)
//                    .frame(width: 35, height: 35)
                
            Image(image)
                .resizable()
                .scaledToFill()
                .frame(width: 60)
                .clipped()
//            }
            
            Text(label)
                .font(.title3)
                .fontWeight(.medium)
                .foregroundStyle(isDarkMode ? .white : .black)
            
            Spacer()
            
            Image(systemName: "chevron.right") // ← Manual chevron
                .foregroundColor(.secondary)
                .padding(.trailing)
        }
        .frame(height: 60)
        .background()
        .clipShape(.rect(cornerRadius: 8))
        .frame(width: .infinity)
//        .padding(.vertical, 4)
    }
}

#Preview {
    let title = "Intermittent fasting"
    let headline = "headline headline headline headline. headline headline headline headline. headline headline headline."
    let heroImage = "FastInfoPreview"
    let color = Color.indigo
    let body = "body body body body body body. body body body body body body body body body body body body."
    let sections = [
        FastInfoSection(heading: "Heading", body: body),
        FastInfoSection(heading: "Heading", body: body),
        FastInfoSection(heading: "Heading", body: body),
    ]
    let infos = [
        InfoRow(title: title, headline: headline, heroImage: heroImage, color: color, likeState: .unset, sections: sections),
        InfoRow(title: title, headline: headline, heroImage: heroImage, color: color, likeState: .unset, sections: sections),
    ]
    let context = PersistenceController.preview.container.viewContext
    
    return FastInfoSectionView(section: InfoSectionRow(label: "label", image: "circle.fill", color: .indigo, infos: infos))
        .environmentObject(FastingManager(context: context))
}
