//
//  CaloriesView.swift
//  BitirmeProjesi
//
//  Created by Zeynep Çelik on 27.10.2025.
//

import SwiftUI

struct MealRecord: Identifiable {
    let id = UUID()
    let name: String
    let calories: Double
    let protein: Double
    let carb: Double
    let fat: Double
}

struct CaloriesView: View {
    @ObservedObject var data: HealthData
    @State private var mealInput: String = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    @State private var calories: Double = 0
    @State private var protein: Double = 0
    @State private var carb: Double = 0
    @State private var fat: Double = 0
    @State private var aiIsLoading = false
    
    @State private var mealHistory: [MealRecord] = []

    let dailyCalorieGoal: Double = 2500
    let dailyProteinGoal: Double = 100
    let dailyCarbGoal: Double = 250
    let dailyFatGoal: Double = 70

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color("LightPurple"), Color.purple.opacity(0.8)],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 30) {
                    Spacer(minLength: 20)
                    
                    VStack(spacing: 6) {
                        Text("Günlük Beslenme Takibi")
                            .font(.system(size: 28, weight: .heavy))
                            .foregroundColor(.white)
                            .shadow(color: Color.purple.opacity(0.6), radius: 3, x: 0, y: 2)

                        Rectangle()
                            .fill(Color.white.opacity(0.4))
                            .frame(width: 220, height: 2)
                            .cornerRadius(2)
                    }
                    .padding(.top, 10)

                    VStack(spacing: 15) {
                        TextField("Ne yediniz? (örnek: 1 tabak pilav)", text: $mealInput)
                            .padding()
                            .background(Color.white.opacity(0.35))
                            .cornerRadius(12)
                            .foregroundColor(.black)
                            .accentColor(.purple)
                            .font(.system(size: 18, weight: .medium))
                            .padding(.horizontal, 40)
                            .multilineTextAlignment(.center)

                        Button(action: analyzeMeal) {
                            if aiIsLoading {
                                ProgressView()
                                    .tint(.white)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Color.purple)
                                    .cornerRadius(25)
                                    .padding(.horizontal, 60)
                            } else {
                                Text("Kaydet")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.purple)
                                    .cornerRadius(25)
                                    .padding(.horizontal, 60)
                            }
                        }
                    }

                    ZStack {
                        Circle()
                            .trim(from: 0, to: 1)
                            .stroke(Color.white.opacity(0.1), lineWidth: 25)
                            .frame(width: 220, height: 220)

                        Circle()
                            .trim(from: 0, to: CGFloat(calories / dailyCalorieGoal))
                            .stroke(
                                AngularGradient(gradient: Gradient(colors: [.green, .yellow, .orange]),
                                                center: .center),
                                style: StrokeStyle(lineWidth: 25, lineCap: .round)
                            )
                            .frame(width: 220, height: 220)
                            .rotationEffect(.degrees(-90))
                            .animation(.easeInOut(duration: 0.5), value: calories)

                        VStack(spacing: 5) {
                            Text("\(Int(max(dailyCalorieGoal - calories, 0)))")
                                .font(.system(size: 48, weight: .bold))
                                .foregroundColor(.white)
                            Text("Kalori kaldı")
                                .foregroundColor(.white.opacity(0.9))
                        }
                    }
                    .padding(.top, 40)

                    VStack(alignment: .leading, spacing: 15) {
                        MacroBar(title: "Karbonhidrat", value: carb, goal: dailyCarbGoal, color: .green)
                        MacroBar(title: "Protein", value: protein, goal: dailyProteinGoal, color: .orange)
                        MacroBar(title: "Yağ", value: fat, goal: dailyFatGoal, color: .blue)
                    }
                    .padding(.horizontal, 40)
                    .padding(.top, 10)

                    if !mealHistory.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Bugün Yedikleriniz")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.top, 20)
                                .padding(.leading, 30)
                            
                            ForEach(mealHistory.reversed()) { meal in
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(meal.name)
                                            .font(.system(size: 18, weight: .medium))
                                            .foregroundColor(.white)
                                        Text("\(Int(meal.calories)) kcal")
                                            .font(.system(size: 14))
                                            .foregroundColor(.white.opacity(0.8))
                                    }
                                    Spacer()
                                    Text("🍽️")
                                        .font(.title2)
                                }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.white.opacity(0.2))
                                .cornerRadius(15)
                                .padding(.horizontal, 30)
                            }
                        }
                    }

                    Spacer(minLength: 60)
                }
            }
        }
        .alert(alertMessage, isPresented: $showAlert) {
            Button("Tamam", role: .cancel) {}
        }
    }

    func analyzeMeal() {
        let lowerMeal = mealInput.lowercased()
        let validKeywords = ["tabak", "adet", "gram", "dilim", "kase", "bardak", "kaşık", "fincan", "porsiyon"]
        let hasQuantity = validKeywords.contains { lowerMeal.contains($0) }
        
        guard hasQuantity else {
            alertMessage = "Lütfen ne kadar yediğinizi belirtin. (örnek: 1 tabak pilav veya 1 dilim pasta)"
            showAlert = true
            return
        }

        aiIsLoading = true

        Task {
            do {
                let result = try await fetchNutritionData(for: mealInput)
                withAnimation(.spring()) {
                    calories += result.calories
                    protein += result.protein
                    carb += result.carb
                    fat += result.fat
                    mealHistory.append(MealRecord(name: mealInput,
                                                  calories: result.calories,
                                                  protein: result.protein,
                                                  carb: result.carb,
                                                  fat: result.fat))
                    mealInput = ""
                }
            } catch {
                alertMessage = "Yapay zeka analizinde bir hata oluştu."
                showAlert = true
            }
            aiIsLoading = false
        }
    }

    func fetchNutritionData(for meal: String) async throws -> (calories: Double, protein: Double, carb: Double, fat: Double) {
       
        await Task.sleep(2_000_000_000)
        return (
            calories: Double.random(in: 150...450),
            protein: Double.random(in: 5...30),
            carb: Double.random(in: 20...70),
            fat: Double.random(in: 5...20)
        )
    }
}

struct MacroBar: View {
    let title: String
    let value: Double
    let goal: Double
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.25))
                    .frame(height: 8)
                Capsule()
                    .fill(color)
                    .frame(width: CGFloat(value / goal) * 260, height: 8)
                    .animation(.easeInOut(duration: 0.4), value: value)
            }

            Text("\(Int(value))/\(Int(goal)) g")
                .foregroundColor(.white.opacity(0.8))
                .font(.subheadline)
        }
    }
}

#Preview {
    CaloriesView(data: HealthData())
}


