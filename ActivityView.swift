//
//  ActivityView.swift
//  BitirmeProjesi
//

import SwiftUI

struct StepHistory: Identifiable {
    let id = UUID()
    let day: String
    let steps: Double
}

struct ActivityView: View {
    @ObservedObject var data: HealthData
    @State private var targetSteps: Int = 10000
    @State private var isHoldingIncrease = false
    @State private var isHoldingDecrease = false

    let stepHistory: [StepHistory] = [
        StepHistory(day: "Pazartesi", steps: 8500),
        StepHistory(day: "Salı", steps: 11000),
        StepHistory(day: "Çarşamba", steps: 7000),
        StepHistory(day: "Perşembe", steps: 9500),
        StepHistory(day: "Cuma", steps: 12500)
    ]

    var progress: Double {
        Double(data.currentSteps) / Double(targetSteps)
    }

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.80, green: 0.88, blue: 1.0),
                    Color(red: 0.88, green: 0.80, blue: 1.0),
                    Color(red: 0.70, green: 0.85, blue: 1.0)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 35) {
                    Text("Adım Takibi")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                        .padding(.top, 10)

                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.25), lineWidth: 22)
                        Circle()
                            .trim(from: 0, to: CGFloat(min(progress, 1.0)))
                            .stroke(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.75, green: 0.65, blue: 1.0),
                                        Color(red: 0.55, green: 0.75, blue: 1.0)
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                style: StrokeStyle(lineWidth: 22, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .animation(.easeOut(duration: 0.5), value: progress)

                        VStack(spacing: 4) {
                            Text("\(data.currentSteps)")
                                .font(.system(size: 42, weight: .bold))
                                .foregroundColor(.white)
                            Text("adım")
                                .font(.headline)
                                .foregroundColor(.white.opacity(0.9))
                            Text("Hedef: \(targetSteps)")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                    .frame(width: 230, height: 230)
                    .padding(.top, 10)

                    VStack(spacing: 12) {
                        Text("Adım Hedefini Ayarla")
                            .font(.headline)
                            .foregroundColor(.white)

                        HStack(spacing: 25) {
                            Button(action: { decreaseSteps() }) {
                                Image(systemName: "minus.circle.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(.white)
                            }
                            .simultaneousGesture(
                                LongPressGesture(minimumDuration: 0.3)
                                    .onEnded { _ in
                                        isHoldingDecrease = true
                                        holdChange(increase: false)
                                    }
                            )
                            .onLongPressGesture(minimumDuration: 0, pressing: { pressing in
                                if !pressing { isHoldingDecrease = false }
                            }, perform: {})

                            Text("\(targetSteps)")
                                .font(.title.bold())
                                .foregroundColor(.white)

                            Button(action: { increaseSteps() }) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(.white)
                            }
                            .simultaneousGesture(
                                LongPressGesture(minimumDuration: 0.3)
                                    .onEnded { _ in
                                        isHoldingIncrease = true
                                        holdChange(increase: true)
                                    }
                            )
                            .onLongPressGesture(minimumDuration: 0, pressing: { pressing in
                                if !pressing { isHoldingIncrease = false }
                            }, perform: {})
                        }
                    }

                    // Son 5 Günlük Geçmiş (kart daha beyaz)
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Son 5 Günlük Geçmiş")
                            .font(.headline)
                            .foregroundColor(.white)

                        ForEach(stepHistory) { history in
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text(history.day)
                                        .foregroundColor(.white.opacity(0.9))
                                    Spacer()
                                    Text("\(Int(history.steps))")
                                        .foregroundColor(.white)
                                }
                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        Capsule()
                                            .fill(Color.white.opacity(0.25))
                                            .frame(height: 8)
                                        Capsule()
                                            .fill(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [
                                                        Color(red: 0.8, green: 0.75, blue: 1.0),
                                                        Color(red: 0.6, green: 0.8, blue: 1.0)
                                                    ]),
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                )
                                            )
                                            .frame(width: CGFloat(min(history.steps / 15000, 1.0)) * geo.size.width, height: 8)
                                    }
                                }
                                .frame(height: 8)
                            }
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.40))
                    .cornerRadius(25)
                    .padding(.horizontal)
                }
            }
        }
    }

    private func increaseSteps() {
        if targetSteps < 50000 { targetSteps += 100 }
    }

    private func decreaseSteps() {
        if targetSteps > 500 { targetSteps -= 100 }
    }

    private func holdChange(increase: Bool) {
        DispatchQueue.global().async {
            while (increase ? isHoldingIncrease : isHoldingDecrease) {
                DispatchQueue.main.async {
                    if increase {
                        increaseSteps()
                    } else {
                        decreaseSteps()
                    }
                }
                usleep(120000)
            }
        }
    }
}

#Preview {
    ActivityView(data: HealthData())
}


