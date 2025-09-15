//
//  FastInfoDetailView.swift
//  FastingApp
//
//  Created by Albraa Adil on 3/4/25.
//

import SwiftUI

enum LikeState {
case like, dislike, unset
}

struct FastInfoSection: Identifiable {
    let id = UUID()
    let heading: String
    let body: String
}


struct FastInfoDetailView: View {
    
    @State var info: InfoRow
//    @State var title: String
//    @State var headline: String
//    @State var heroImage: String
//    @State var color: Color
//    @State var likeState: LikeState = .unset
//    @State var sections: [FastInfoSection]
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .center, spacing: 20) {
                //MARK: - HERO IMAGE
                Image(info.heroImage)
                    .resizable()
                    .scaledToFill()
                
                VStack(alignment: .leading) {
                    //MARK: - TITLE
                    Text(info.title)
                        .font(.title)
                        .fontWeight(.heavy)
                        .multilineTextAlignment(.leading)
                        .padding(.vertical, 8)
                        .foregroundColor(info.color)
                    
                    //MARK: - HEADLINE
                    Text(info.headline)
                        .multilineTextAlignment(.leading)
                        .foregroundColor(.primary)
//                        .padding(.leading)
                    
                    ForEach(info.sections, id: \.id) { section in
                        Group {
                            Text(section.heading)
                                .font(.title3)
                                .fontWeight(.bold)
                                .multilineTextAlignment(.leading)
                                .overlay(
                                    // Underline that matches text width
                                    GeometryReader { geometry in
                                        Rectangle()
                                            .frame(width: geometry.size.width,
                                                   height: 6)
                                            .foregroundColor(info.color)
                                            .offset(y: geometry.size.height + 2)
                                    }
                                )
                                .padding(.vertical)
                                
                            Text(section.body)
                                .multilineTextAlignment(.leading)
                                .layoutPriority(1)
//                                .padding(.leading)
                        }
                    }
                    
                    //MARK: - Like & Dislike
                    HStack {
                        Spacer()
                        Spacer()
                        
                        Button("like", systemImage: info.likeState == .like ? "hand.thumbsup.fill" : "hand.thumbsup") {
                            
                        }
                        .labelStyle(.iconOnly)
                        
                        Spacer()
                        
                        Button("dislike", systemImage: info.likeState == .dislike ? "hand.thumbsdown.fill" : "hand.thumbsdown") {
                            
                        }
                        .labelStyle(.iconOnly)
                        
                        Spacer()
                        Spacer()
                    }
                    .font(.title2)
                    .padding(.vertical, 20)
                }
                .padding(.horizontal)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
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
    
    return FastInfoDetailView(info: InfoRow(title: title, headline: headline, heroImage: heroImage, color: color, likeState: .unset, sections: sections))
}
