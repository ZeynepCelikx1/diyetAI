import SwiftUI
import FirebaseFirestore
import FirebaseAuth

struct WeightView: View {
    @ObservedObject var data: HealthData
    @State private var weight: Double = 75
    @State private var height: Double = 170
    @State private var bmi: Double? = nil
    @State private var showAlert = false

    let minWeight: Double = 30
    let maxWeight: Double = 160

    @State private var isIncrementing = false
    @State private var isDecrementing = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.purple.opacity(0.85), Color("LightPurple")],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 45) {
                Spacer()

                Text("Kilonuzu Girin")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 20)

                ZStack {
                    Circle()
                        .trim(from: 0.0, to: 1.0)
                        .stroke(
                            AngularGradient(gradient: Gradient(colors: [.purple, .blue, .pink]),
                                            center: .center),
                            style: StrokeStyle(lineWidth: 18, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .shadow(color: .white.opacity(0.3), radius: 10, x: 0, y: 4)

                    Circle()
                        .fill(Color.white.opacity(0.15))
                        .frame(width: 250, height: 250)
                        .shadow(radius: 5)

                    VStack(spacing: 6) {
                        Text(String(format: "%.0f", weight))
                            .font(.system(size: 70, weight: .bold))
                            .foregroundColor(.white)
                            .shadow(radius: 5)

                        Text("kg")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                    }

                    Circle()
                        .strokeBorder(Color.white.opacity(0.6), lineWidth: 2)
                        .frame(width: 260, height: 260)
                        .overlay(
                            Circle()
                                .trim(from: 0, to: CGFloat((weight - minWeight) / (maxWeight - minWeight)))
                                .stroke(Color.orange, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                                .shadow(color: .orange.opacity(0.6), radius: 8)
                        )
                        .animation(.easeInOut(duration: 0.2), value: weight)

                    HStack(spacing: 80) {
                        Button(action: { decrementOnce() }) {
                            Image(systemName: "minus.circle.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.white)
                                .shadow(radius: 5)
                        }
                        .simultaneousGesture(
                            LongPressGesture(minimumDuration: 0.2)
                                .onEnded { _ in
                                    isDecrementing = true
                                    holdDecrement()
                                }
                        )
                        .simultaneousGesture(
                            DragGesture(minimumDistance: 0)
                                .onEnded { _ in
                                    isDecrementing = false
                                }
                        )

                        Button(action: { incrementOnce() }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.white)
                                .shadow(radius: 5)
                        }
                        .simultaneousGesture(
                            LongPressGesture(minimumDuration: 0.2)
                                .onEnded { _ in
                                    isIncrementing = true
                                    holdIncrement()
                                }
                        )
                        .simultaneousGesture(
                            DragGesture(minimumDistance: 0)
                                .onEnded { _ in
                                    isIncrementing = false
                                }
                        )
                    }
                    .offset(y: 160)
                }
                .frame(width: 300, height: 300)

                VStack(spacing: 20) {
                    Text("Boyunuzu Girin")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.top, 10)

                    TextField("Boyunuzu Girin (cm)", value: $height, formatter: NumberFormatter())
                        .keyboardType(.numberPad)
                        .padding()
                        .background(Color.white.opacity(0.3))
                        .cornerRadius(12)
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)

                    Button(action: {
                        
                        saveWeightAndHeightToFirestore()
                        if height == 0 {
                            showAlert = true
                        }
                    }) {
                        Text("Kaydet")
                            .font(.headline)
                            .foregroundColor(.purple)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(25)
                            .padding(.horizontal, 60)
                    }
                    .alert("Lütfen boy ve kilo bilgilerini giriniz.", isPresented: $showAlert) {
                        Button("Tamam", role: .cancel) {}
                    }

                    // BMI SONUCU
                    if let bmi = bmi {
                        VStack(spacing: 5) {
                            Text(String(format: "BMI: %.1f", bmi))
                                .font(.title2.bold())
                                .foregroundColor(.white)

                            Text(bmiCategory(for: bmi))
                                .font(.headline)
                                .foregroundColor(colorForBMI(bmi))
                        }
                        .padding(.top, 10)
                    }
                }

                Spacer()
            }
        }
    }
    
    // MARK: - Firestore Kayıt
    func saveWeightAndHeightToFirestore() {
        guard let user = Auth.auth().currentUser else {
            print("⚠️ Kullanıcı giriş yapmamış.")
            return
        }

        // HealthData güncelle
        data.currentWeight = weight
        data.heightInCm = height
        calculateBMI()

        let db = Firestore.firestore()

        let userData: [String: Any] = [
            "weight": weight,
            "height": height,
            "bmi": bmi ?? 0,
            "updatedAt": Timestamp()
        ]

        db.collection("users").document(user.uid).setData(userData, merge: true) { error in
            if let error = error {
                print("❌ Firestore hata: \(error.localizedDescription)")
            } else {
                print("✅ Firestore'a başarıyla kaydedildi!")
            }
        }
    }


    // MARK: - BMI Hesaplama
    func calculateBMI() {
        let calculatedBMI = weight / pow(height / 100, 2)
        self.bmi = calculatedBMI
    }

    func bmiCategory(for bmi: Double) -> String {
        switch bmi {
        case ..<18.5: return "Zayıf"
        case 18.5..<25: return "Normal"
        case 25..<30: return "Kilolu"
        default: return "Obez"
        }
    }

    func colorForBMI(_ bmi: Double) -> Color {
        switch bmi {
        case ..<18.5: return .blue
        case 18.5..<25: return .green
        case 25..<30: return .yellow
        default: return .red
        }
    }

    // MARK: - Kilo Artırma/Azaltma
    func decrementOnce() {
        withAnimation(.easeInOut(duration: 0.1)) {
            weight = max(minWeight, weight - 1)
        }
    }

    func incrementOnce() {
        withAnimation(.easeInOut(duration: 0.1)) {
            weight = min(maxWeight, weight + 1)
        }
    }

    func holdDecrement() {
        DispatchQueue.global(qos: .userInteractive).async {
            while isDecrementing {
                DispatchQueue.main.async {
                    withAnimation(.easeOut(duration: 0.05)) {
                        weight = max(minWeight, weight - 1)
                    }
                }
                usleep(70000)
            }
        }
    }

    func holdIncrement() {
        DispatchQueue.global(qos: .userInteractive).async {
            while isIncrementing {
                DispatchQueue.main.async {
                    withAnimation(.easeOut(duration: 0.05)) {
                        weight = min(maxWeight, weight + 1)
                    }
                }
                usleep(70000)
            }
        }
    }
}

#Preview {
    WeightView(data: HealthData())
}


