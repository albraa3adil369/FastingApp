//
//  ProgressRing.swift
//  FastingApp
//
//  Created by Albraa Adil on 2/20/25.
//

import SwiftData
import SwiftUI

//struct FastingZone: Identifiable {
//   let id = UUID()
//   let period: Double
//   let image: String
//}

enum FastingZone: String, CaseIterable {
    case anabolic, catabolic, fatBurn, ketosis
    case testZone
    
    var displayName: String {
        switch self {
        case .anabolic:
            return "Anabolic"
        case .catabolic:
            return "Catabolic"
        case .fatBurn:
            return "Fat burning"
        case .ketosis:
            return "Ketosis"
        case .testZone:
            return "Test Zone"
        }
    }
    var period: Double {
        switch self {
        case .anabolic:
            return 4
        case .catabolic:
            return 16
        case .fatBurn:
            return 24
        case .ketosis:
            return 72
        case .testZone:
            return 1/200
        }
    }
    var image: String {
        switch self {
        case .anabolic:
            return "wrench.fill"
        case .catabolic:
            return "bolt.fill"
        case .fatBurn:
            return "flame.circle"
        case .ketosis:
            return "flame.fill"
        case .testZone:
            return "shift.fill"
        }
    }
}

struct ProgressRing: View {
    
    @EnvironmentObject var fastingManager: FastingManager
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            //MARK: - Placeholder Ring
            Circle()
                .stroke(lineWidth: 20)
                .foregroundColor(.gray)
                .opacity(0.1)
            
            //MARK: - Colored Ring
            Circle()
                .trim(from: 0.0, to: min(fastingManager.progress, 1.0))
                .stroke(AngularGradient(gradient: Gradient(colors: [Color(#colorLiteral(red: 0, green: 0.4376661479, blue: 1, alpha: 1)), Color(#colorLiteral(red: 1, green: 0.1330932975, blue: 0.8255288005, alpha: 0.8470588235)), Color(#colorLiteral(red: 0.9795100093, green: 0.5504355431, blue: 0.9884154201, alpha: 1)), Color(#colorLiteral(red: 0, green: 0.9642470479, blue: 0.974630177, alpha: 1)), Color(#colorLiteral(red: 0, green: 0.4376661479, blue: 1, alpha: 1))]), center: /*@START_MENU_TOKEN@*/.center/*@END_MENU_TOKEN@*/), style: StrokeStyle(lineWidth: 15.0, lineCap: .round, lineJoin: .round))
                .rotationEffect(Angle(degrees: -90))
                .animation(.easeInOut(duration: 1.0), value: fastingManager.progress)
            
            ForEach(FastingZone.allCases, id: \.self) { zone in
                if fastingManager.fastingPlan.fastingPeriod > zone.period {
                    NavigationLink(destination: Text(zone.displayName).font(.title)) {
                        ZStack {
                            Circle()
                                .fill(fastingManager.elapsedTime/3600 > zone.period ? .blue : .white)
                                .shadow(color: .blue.opacity(1), radius: 8)
                            
                            
                            Circle()
                                .stroke(.black, lineWidth: 0.5)
                            
                            Image(systemName: zone.image)
                                .resizable()
                                .scaledToFit()
                            
                                .foregroundStyle(.black)
                                .rotationEffect(.degrees(-(90 + (zone.period*360/fastingManager.fastingPlan.fastingPeriod))))
                            
                                .padding(fastingManager.elapsedTime/3600 > zone.period ? 10 : 4)
                                .frame(width: fastingManager.elapsedTime/3600 > zone.period ? 40 : 20)
                            
                        }
                    }
                    .foregroundStyle(Color(uiColor: .systemBackground))
                    .frame(width: fastingManager.elapsedTime/3600 > zone.period ? 40 : 20)
                    .offset(x: -125)
                    .rotationEffect(.degrees(90 + (zone.period*360/fastingManager.fastingPlan.fastingPeriod)))
                    .animation(.easeInOut, value: fastingManager.elapsedTime/3600 > zone.period)
//                    }
                }
            }
            
//            ZStack {
//                Circle()
//    //                .stroke(lineWidth: 15)
//                    .fill(fastingManager.elapsedTime/3600 > 0 ? .blue : .white)
//                    .shadow(color: .blue.opacity(1), radius: 8)
////                    .overlay(alignment: .center) {
////                        Image(systemName: "plus.circle.fill")
//                
////                        Image(systemName: "wrench.fill")
////                        Image(systemName: "bolt.fill")
////                        Image(systemName: "flame.circle")
//                        Image(systemName: "flame.fill")
//                            .foregroundStyle(.black)
//                            .rotationEffect(.degrees(-90))
////                    }
//                
//            }
//            .foregroundStyle(Color(uiColor: .systemBackground))
//            .frame(width: 40)
//            .offset(x: -125)
//            .rotationEffect(.degrees(90))
//            
//            if fastingManager.fastingPlan.fastingPeriod > 1/120 {
//                Circle()
//                    .fill(fastingManager.elapsedTime/3600 > 1/120 ? .blue : .white)
//                    .foregroundStyle(Color(uiColor: .systemBackground))
//                    .shadow(color: .blue.opacity(1), radius: 8)
//                    .frame(width: 40)
//                    .offset(x: -125)
//                    .rotationEffect(.degrees(90 + ((1/120)*360/fastingManager.fastingPlan.fastingPeriod)))
//            }
//            if fastingManager.fastingPlan.fastingPeriod > 4 {
//                Circle()
//                    .fill(fastingManager.elapsedTime/3600 > 4 ? .blue : .white)
//                    .foregroundStyle(Color(uiColor: .systemBackground))
//                    .shadow(color: .blue.opacity(1), radius: 8)
//                    .frame(width: 40)
//                    .offset(x: -125)
//                    .rotationEffect(.degrees(90 + (4*360/fastingManager.fastingPlan.fastingPeriod)))
//            }
//            if fastingManager.fastingPlan.fastingPeriod > 16 {
//                Circle()
//                    .fill(fastingManager.elapsedTime/3600 > 16 ? .blue : .white)
//                    .foregroundStyle(Color(uiColor: .systemBackground))
//                    .shadow(color: .blue.opacity(1), radius: 8)
//                    .frame(width: 40)
//                    .offset(x: -125)
//                    .rotationEffect(.degrees(90 + (16*360/fastingManager.fastingPlan.fastingPeriod)))
//            }
//            if fastingManager.fastingPlan.fastingPeriod > 24 {
//                Circle()
//                    .fill(fastingManager.elapsedTime/3600 > 24 ? .blue : .white)
//                    .foregroundStyle(Color(uiColor: .systemBackground))
//                    .shadow(color: .blue.opacity(1), radius: 8)
//                    .frame(width: 40)
//                    .offset(x: -125)
//                    .rotationEffect(.degrees(90 + (24*360/fastingManager.fastingPlan.fastingPeriod)))
//            }
            
            
            VStack(spacing: 30) {
                if fastingManager.fastingState == .notStarted {
                    //MARK: - Upcoming Fast
                    VStack(spacing: 5) {
                         Text("Upcoming fast")
                            .opacity(0.7)
                        Text("\(fastingManager.fastingPlan.fastingPeriod.formatted()) Hours")
                            .font(.title)
                            .fontWeight(.bold)
                    }
                } else {
                    //MARK: - Elapsed Time
                    VStack(spacing: 5) {
                        Text("Elapsed time (\(fastingManager.progress.formatted(.percent)))")
                            .opacity(0.7)
                        Text(fastingManager.startTime, style: .timer)
                            .font(.title)
                            .fontWeight(.bold)
                    }
                    .padding(.top)
                    
                    //MARK: - Remaining Time
                    VStack(spacing: 5) {
                        if !fastingManager.elapsed {
                            Text("Remaining time (\((1 - fastingManager.progress).formatted(.percent)))")
                                .opacity(0.7)
                        } else {
                            Text("Extra time")
                                .opacity(0.7)
                        }
                        Text(fastingManager.endTime, style: .timer)
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                }
            }
        }
        .frame(width: 250, height: 250)
        .padding()
        .onReceive(timer) { _ in
            // This forces the view to refresh every second
            self.fastingManager.objectWillChange.send()
        }
    }
}

struct ProgressRing_Previews: PreviewProvider {
    static var previews: some View {
        let context = PersistenceController.preview.container.viewContext
        return ProgressRing()
            .environment(\.managedObjectContext, context)
            .environmentObject(FastingManager(context: context))
    }
}
