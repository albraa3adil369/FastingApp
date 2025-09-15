//
//  FastingInformations.swift
//  FastingApp
//
//  Created by Albraa Adil on 3/4/25.
//

import SwiftUI

struct InfoSectionRow: Identifiable {
    let id = UUID()
    let label: String
    let image: String
    let color: Color
//    let destination: AnyView
    var infos: [InfoRow] = []
}

struct FastingInformations: View {
    
    @EnvironmentObject var fastingManager: FastingManager
    
    @State private var infos: [InfoRow] = []
    var rows: [InfoSectionRow] {[
        InfoSectionRow(label: "About Fast", image: "clock.fill", color: .blue, infos: infos),
        InfoSectionRow(label: "Benefits", image: "checkmark.circle.fill", color: .green),
        InfoSectionRow(label: "Health considerations", image: "heart.fill", color: .pink),
        InfoSectionRow(label: "General tips", image: "lightbulb.max.fill", color: .yellow),
    ]}
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                List {
                    ForEach(rows, id: \.id) { row in
                        NavigationLink(destination: FastInfoSectionView(section: row).environmentObject(fastingManager)) {
                            InfoSectionRowView(image: row.image, color: row.color, label: row.label)
                        }
                    }
                }
                .listRowSpacing(12)
            }
            .navigationTitle("Fasting Informations")
//            .background(.thinMaterial)
            .onAppear {
                fetchInfos()
            }
        }
    }
    
    // MARK: - API Call
    func fetchInfos() {
        let sections = [
            FastInfoSection(heading: "Heading", body: "body body body body body body. body body body body body body body body body body body body."),
            FastInfoSection(heading: "Heading", body: "body body body body body body. body body body body body body body body body body body body."),
            FastInfoSection(heading: "Heading", body: "body body body body body body. body body body body body body body body body body body body."),
        ]
        let headline = "headline headline headline headline headline headline headline headline "
        let defaultInfos = [
            InfoRow(title: "Intermittent fasting", headline: headline, heroImage: "FastInfoPreview", color: Color.cyan, likeState: .unset, sections: sections),
            InfoRow(title: "Intermittent fasting", headline: headline, heroImage: "FastInfoPreview", color: Color.orange, likeState: .unset, sections: sections),
        ]
        DispatchQueue.main.async {
            self.infos = defaultInfos
        }
    }
}

struct InfoSectionRowView: View {
    var image: String = "star"
    var color: Color = .blue
    var label: String = "Label"
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color)
                    .frame(width: 35, height: 35)
                
                Image(systemName: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 25, height: 25)
                    .foregroundStyle(.white)
            }
            
            Text(label)
                .font(.title3)
                .fontWeight(.medium)
        }
        .padding(.vertical, 4)
    }
}

//#Preview {
//    FastingInformations()
//}
struct FastingInformations_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        return FastingInformations()
            .environment(\.managedObjectContext, context)
            .environmentObject(FastingManager(context: context))
            .environmentObject(PhotoStorage.shared)
    }
}
