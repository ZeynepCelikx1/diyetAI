
//
// HomeView.swift
//  BitirmeProjesi
//
//  Created by ZEYNEP ÇELİK on 24.10.2025.
//


import SwiftUI

struct HomeView: View {
    @ObservedObject var data: HealthData
    @State private var today = Date()
    @State private var showCards = false

    let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationView{
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Merhaba!")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.purple)
                   
                    HStack {
                        Image(systemName: "calendar")
                            .foregroundColor(.purple)
                        Text(today.formatted(date: .abbreviated, time: .omitted))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(10)
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                }
                .padding(.top, 10)
                
                LazyVGrid(columns: columns, spacing: 18) {
                    ForEach(Array(cards.enumerated()), id: \.offset) { index, card in
                        NavigationLink(destination: card.destination) {
                            metricCard(
                                imageName: card.imageName,
                                title: card.title,
                                value: card.value,
                                goal: card.goal
                            )
                            .opacity(showCards ? 1 : 0)
                            .offset(y: showCards ? 0 : 30)
                            .animation(.easeOut(duration: 0.5).delay(Double(index) * 0.15), value: showCards)
                        }
                    }
                }
                
                Text("Bugün ne yapmak istersin?")
                    .font(.title2)
                    .padding(.top, 40)
                    .opacity(showCards ? 1 : 0)
                    .animation(.easeOut(duration: 0.6).delay(0.6), value: showCards)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        shortcutCard(title: "Tarifler", systemImage: "book.pages.fill", color: .purple)
                        shortcutCard(title: "Evde Ne Var?", systemImage: "wand.and.stars", color: .indigo)
                        shortcutCard(title: "Market Ürünleri", systemImage: "cart.fill", color: .teal)
                        shortcutCard(title: "Haftalık Plan", systemImage: "calendar.badge.clock", color: .pink)
                    }
                    .padding(.vertical, 4)
                    .opacity(showCards ? 1 : 0)
                    .offset(y: showCards ? 0 : 20)
                    .animation(.easeOut(duration: 0.6).delay(0.8), value: showCards)
                }
                
                Spacer()
            }
            .padding(.horizontal)
        }
    }
            .background(Color(.systemGray6))
            
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation {
                        showCards = true
                    }
                }
            }
        
    }

    var cards: [(imageName: String, title: String, value: String, goal: String, destination: AnyView)] {
        [
            ("waterBackground", "Su",
             "\(String(format: "%.1f", Double(data.currentWaterML)/1000.0)) L",
             "Hedef \(String(format: "%.1f", data.dailyWaterGoalL)) L",
             AnyView(WaterView(data: data))),

            ("weightBackground", "Kilo",
             "\(String(format: "%.1f", data.currentWeight)) kg",
             "Hedef \(Int(data.goalWeight)) kg",
             AnyView(WeightView(data: data))),

            ("caloriesBackground", "Kalori",
             "\(data.currentCalories) kcal",
             "Hedef \(data.dailyCalorieGoal)",
             AnyView(CaloriesView(data: data))),

            ("activityBackground", "Aktivite",
             "\(data.currentSteps) adım",
             "Hedef \(data.dailyStepGoal)",
             AnyView(ActivityView(data: data)))
        ]
    }

    func metricCard(imageName: String, title: String, value: String, goal: String) -> some View {
        ZStack(alignment: .topLeading) {
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 190)
                .clipped()
                .cornerRadius(22)

            LinearGradient(
                gradient: Gradient(colors: [.black.opacity(0.05), .black.opacity(0.4)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .cornerRadius(22)

            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.black)
                        .offset(x: 1, y: 1)
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                }
                .padding(.top, 15)
                .padding(.leading, 15)

                Spacer()

                VStack(alignment: .leading, spacing: 4) {
                    ZStack {
                        Text(value)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                            .offset(x: 1, y: 1)
                        Text(value)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }

                    ZStack {
                        Text(goal)
                            .font(.footnote)
                            .foregroundColor(.black)
                            .offset(x: 1, y: 1)
                        Text(goal)
                            .font(.footnote)
                            .foregroundColor(.white)
                    }
                }
                .padding([.leading, .bottom], 15)
            }
        }
        .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 4)
    }

    func shortcutCard(title: String, systemImage: String, color: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 22))
            Text(title)
                .font(.system(size: 18, weight: .semibold))
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 22)
        .background(color.opacity(0.15))
        .foregroundColor(color)
        .cornerRadius(25)
        .shadow(color: color.opacity(0.2), radius: 4, x: 0, y: 2)
    }

}

#Preview {
    HomeView(data: HealthData())
}


