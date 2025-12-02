//
//  WaterView.swift
//  BitirmeProjesi
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct WaterView: View {
    @ObservedObject var data: HealthData
    @State private var addedWater: Double = 500
    @State private var showingGoalSheet = false
    @State private var tempGoal: Double = 2500
    
    var percentage: Int {
        let ratio = Double(data.currentWaterML) / (data.dailyWaterGoalL * 1000)
        return max(Int(ratio * 100), 0)
    }
    
    var motivationMessage: String {
        switch percentage {
        case 0:
            return "Su içmeden de yaşayabiliyorsun 🌵"
        case 1...20:
            return "Az suyla idare ediyorsun 💧"
        case 21...40:
            return "Biraz daha su içebilirsin 💦"
        case 41...60:
            return "Su kaynakları sizindir! 🦆"
        case 61...80:
            return "Suyuna iyi doydun 🐬"
        default:
            return "Günlük hedefine ulaştın! 🐳"
        }
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color("LightPurple").opacity(0.1),
                    Color.cyan.opacity(0.9),
                    Color.white.opacity(0.9)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                
                VStack(spacing: 5) {
                    Text("Merhaba")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 2, x: 1, y: 1)
                    Text(motivationMessage)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.25))
                                .blur(radius: 2)
                        )
                        .foregroundColor(.white)
                        .shadow(color: .gray.opacity(0.1), radius: 2, x: 0, y: 1)
                    
                }
                .padding(.top, 40)
                
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.25), lineWidth: 18)
                        .frame(width: 180, height: 180)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(min(Double(data.currentWaterML) / (data.dailyWaterGoalL * 1000), 1.0)))
                        .stroke(
                            AngularGradient(
                                gradient: Gradient(colors: [Color.cyan, Color.white]),
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 18, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .frame(width: 180, height: 180)
                        .animation(.easeOut(duration: 0.8), value: data.currentWaterML)
                    
                    VStack(spacing: 6) {
                        Text("%\(percentage)")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.white)
                        Text("\(data.currentWaterML) ml")
                            .foregroundColor(.white.opacity(0.9))
                            .fontWeight(.medium)
                    }
                }
                .padding(.top, 10)
                
                VStack(spacing: 8) {
                    Text("Günlük Hedef \(Int(data.dailyWaterGoalL * 1000)) ml")
                        .foregroundColor(.white)
                        .font(.headline)
                    
                    Button(action: { showingGoalSheet = true }) {
                        Text("Hedefi Güncelle")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.cyan)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 25)
                            .background(Color.white)
                            .cornerRadius(20)
                            .shadow(color: .black.opacity(0.15), radius: 3, x: 1, y: 2)
                    }
                    .sheet(isPresented: $showingGoalSheet) {
                        VStack(spacing: 25) {
                            Text("💧 Günlük Su Hedefini Belirle")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.top, 30)
                            
                            VStack {
                                Text("\(Int(tempGoal)) ml")
                                    .font(.title)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.cyan)
                                Slider(value: $tempGoal, in: 1000...5000, step: 100)
                                    .accentColor(.cyan)
                                    .padding(.horizontal)
                            }
                            
                            Button(action: {
                                data.dailyWaterGoalL = tempGoal / 1000
                                showingGoalSheet = false
                            }) {
                                Text("Kaydet")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.cyan)
                                    .foregroundColor(.white)
                                    .cornerRadius(15)
                            }
                            .padding(.horizontal)
                            
                            Spacer()
                        }
                        .presentationDetents([.medium])
                        .padding()
                    }
                }
                
                Spacer()
                
                VStack(spacing: 18) {
                    HStack {
                        Image(systemName: "drop.fill")
                            .foregroundColor(.cyan)
                        TextField("", value: $addedWater, formatter: NumberFormatter())
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.black)
                            .frame(width: 80)
                            .font(.system(size: 20, weight: .medium))
                        Text("(ml)")
                            .foregroundColor(.gray)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.1), radius: 3, x: 1, y: 2)
                    
                    Button(action: {
                        let newTotal = data.currentWaterML + Int(addedWater)
                        
                        if newTotal <= Int(data.dailyWaterGoalL * 1000) {
                            data.currentWaterML = newTotal
                        } else {
                            data.currentWaterML = Int(data.dailyWaterGoalL * 1000)
                        }
                        
                        saveWaterDataToFirestore()   // 🔥 Firestore’a kaydet
                    }) {
                        Text("HIZLI EKLE")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.cyan)
                            .cornerRadius(20)
                            .shadow(color: .black.opacity(0.2), radius: 3, x: 1, y: 2)
                    }
                    .padding(.horizontal)

                    
                    NavigationLink {
                        DrinkMenuView(data: data)
                    } label: {
                        HStack {
                            Image(systemName: "cup.and.saucer.fill")
                                .foregroundColor(.cyan)
                            Text("İçecek Menüsü")
                                .font(.headline)
                                .foregroundColor(.cyan)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.15), radius: 3, x: 1, y: 2)
                    }
                    
                }
            }
            .padding()
        }.onAppear {
            checkAndResetDailyWater()
        }

        
       
}
    
    func saveWaterDataToFirestore() {
        guard let user = Auth.auth().currentUser else {
            print("⚠️ Kullanıcı giriş yapmamış.")
            return
        }

        let db = Firestore.firestore()
        
        let userData: [String: Any] = [
            "currentWaterML": data.currentWaterML,
            "dailyWaterGoalL": data.dailyWaterGoalL,
            "lastResetDate": Timestamp()   // 🔥 Son güncelleme
        ]

        db.collection("users").document(user.uid).setData(userData, merge: true) { error in
            if let error = error {
                print("❌ Firestore Hatası: \(error.localizedDescription)")
            } else {
                print("💧 Su verisi Firestore’a kaydedildi!")
            }
        }
    }

    
    func checkAndResetDailyWater() {
        guard let user = Auth.auth().currentUser else { return }

        let db = Firestore.firestore()
        let docRef = db.collection("users").document(user.uid)

        docRef.getDocument { snapshot, error in
            if let data = snapshot?.data(),
               let lastReset = (data["lastResetDate"] as? Timestamp)?.dateValue() {

                let calendar = Calendar.current
                if !calendar.isDateInToday(lastReset) {
                    // 🔥 Yeni güne geçilmiş → resetle
                    self.data.currentWaterML = 0

                    docRef.updateData([
                        "currentWaterML": 0,
                        "lastResetDate": Timestamp()
                    ])

                    print("🔄 Yeni gün! Su verileri sıfırlandı.")
                }
            }
        }
    }
}



#Preview {
    WaterView(data: HealthData())
}


