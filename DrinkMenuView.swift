//
//  DrinkMenuView.swift
//  BitirmeProjesi
//
//  Updated layout: separator below Bitki Çayı + miktar section follows directly
//

import SwiftUI

struct DrinkMenuView: View {
    @ObservedObject var data: HealthData
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedDrink: String? = nil
    @State private var selectedAmount: Int? = nil
    @State private var customAmount: String = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    let drinksLeft = [
        ("Çay", "cup.and.saucer.fill"),
        ("Meyve Suyu", "cup.and.saucer"),
        ("Süt Ürünleri", "carton.fill")
    ]
    let drinksRight = [
        ("Kahve", "mug.fill"),
        ("Gazlı İçecek", "bubbles.and.sparkles"),
        ("Bitki Çayı", "leaf.fill")
    ]
    
    let amounts = [
        ("Çay Bardağı", 100),
        ("Su Bardağı", 200),
        ("Fincan", 250),
        ("Kutu İçecek", 330),
        ("Yarım Litre", 500),
        ("Büyük Şişe", 1000)
    ]
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.55, green: 0.80, blue: 1.0),
                    Color(red: 0.35, green: 0.70, blue: 1.0)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    
                    HStack {
                        Spacer()
                        Text("İçecek Menüsü")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark")
                                .font(.title3)
                                .foregroundColor(.white.opacity(0.9))
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    Button(action: {
                        selectedDrink = "Su"
                    }) {
                        HStack {
                            Image(systemName: "drop.fill")
                                .font(.title2)
                                .foregroundColor(.blue)
                            Text("Su")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.blue)
                            Spacer()
                            if selectedDrink == "Su" {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.white.opacity(0.9))
                        .cornerRadius(30)
                        .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 2)
                        .padding(.horizontal, 50)
                    }
                    
                    HStack(alignment: .top, spacing: 20) {
                        VStack(spacing: 15) {
                            ForEach(drinksLeft, id: \.0) { drink in
                                drinkButton(drink)
                            }
                        }
                        VStack(spacing: 15) {
                            ForEach(drinksRight, id: \.0) { drink in
                                drinkButton(drink)
                            }
                        }
                    }
                    .padding(.horizontal, 40)
                    
                    Rectangle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.white.opacity(0.9),
                                    Color.blue.opacity(0.6),
                                    Color.white.opacity(0.9)
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(height: 1.5)
                        .cornerRadius(1)
                        .padding(.horizontal, 50)
                        .padding(.top, 5)

                    VStack(spacing: 15) {
                        Text("Miktar Seçin")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.top, 10)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                            ForEach(amounts, id: \.0) { amount in
                                Button(action: {
                                    selectedAmount = amount.1
                                }) {
                                    VStack(spacing: 4) {
                                        Text(amount.0)
                                            .font(.system(size: 15))
                                            .foregroundColor(.blue)
                                        Text("\(amount.1) ml")
                                            .font(.system(size: 15, weight: .bold))
                                            .foregroundColor(.blue)
                                    }
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Color.white.opacity(selectedAmount == amount.1 ? 1.0 : 0.85))
                                    .cornerRadius(18)
                                    .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 2)
                                }
                            }
                        }
                        .padding(.horizontal, 40)
                    }

                    
                    VStack(spacing: 12) {
                        TextField("Miktar Girin (ml)", text: $customAmount)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.center)
                            .padding()
                            .background(Color.white.opacity(0.9))
                            .cornerRadius(20)
                            .frame(width: 250)
                        
                        Button(action: {
                            addDrink()
                        }) {
                            Text("Ekle")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue.opacity(0.85))
                                .cornerRadius(20)
                                .padding(.horizontal, 90)
                        }
                    }
                    .padding(.bottom, 40)
                }
                .padding(.top, 20)
            }
        }
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Uyarı"), message: Text(alertMessage), dismissButton: .default(Text("Tamam")))
        }
    }
    
    @ViewBuilder
    private func drinkButton(_ drink: (String, String)) -> some View {
        Button(action: {
            selectedDrink = drink.0
        }) {
            HStack {
                Image(systemName: drink.1)
                    .font(.title2)
                    .foregroundColor(.blue)
                Text(drink.0)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.blue)
                Spacer()
                if selectedDrink == drink.0 {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.blue)
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.white.opacity(0.9))
            .cornerRadius(25)
            .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 2)
        }
    }
    
    private func addDrink() {
        guard let drink = selectedDrink else {
            alertMessage = "Lütfen önce içecek türünü seçin."
            showAlert = true
            return
        }
        
        let addedAmount = selectedAmount ?? Int(customAmount) ?? 0
        if addedAmount <= 0 {
            alertMessage = "Lütfen geçerli bir miktar girin."
            showAlert = true
            return
        }
        
        data.currentWaterML += addedAmount
        alertMessage = "\(drink) eklendi: \(addedAmount) ml 💧"
        showAlert = true
    }
}

#Preview {
    DrinkMenuView(data: HealthData())
}


