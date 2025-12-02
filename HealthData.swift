import Foundation
import HealthKit
import FirebaseFirestore
import FirebaseAuth


class HealthKitManager {
    let healthStore = HKHealthStore()
    private let typesToRead: Set<HKObjectType> = [
        HKObjectType.quantityType(forIdentifier: .stepCount)!,
        HKObjectType.quantityType(forIdentifier: .bodyMass)!,
    ]
    
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        completion(true)
    }
    
    func fetchStepCount(completion: @escaping (Int) -> Void) {
        completion(Int.random(in: 7000...11000))
    }
}

class HealthData: ObservableObject {
    @Published var userName: String = "Zeynep Çelik"
    @Published var currentWeight: Double = 75.0
    @Published var goalWeight: Double = 65.0
    @Published var heightInCm: Double? = 170.0
    
    @Published var currentWaterML: Int = 0
    @Published var dailyWaterGoalL: Double = 3.5
    
    @Published var currentCalories: Int = 750
    @Published var dailyCalorieGoal: Int = 2500
    
    @Published var currentSteps: Int = 7800
    @Published var dailyStepGoal: Int = 10000
    
    // Makro hedefleri
    @Published var goalProteinG: Int = 100
    @Published var goalFatG: Int = 70
    @Published var goalCarbG: Int = 250

    @Published var consumedProteinG: Int = 30
    @Published var consumedFatG: Int = 15
    @Published var consumedCarbG: Int = 45

    let healthManager = HealthKitManager()

    
    init() {
        loadInitialData()
    }
    
    
    // MARK: - HealthKit başlangıç verisi
    func loadInitialData() {
        healthManager.fetchStepCount { fetchedSteps in
            DispatchQueue.main.async {
                self.currentSteps = fetchedSteps
            }
        }
    }

    
    // MARK: - Yemek makrolarını ekleme
    func addMealMacros(protein: Int, fat: Int, carb: Int) {
        self.consumedProteinG += protein
        self.consumedFatG += fat
        self.consumedCarbG += carb
    }
    
    // MARK: - Firestore Su Loglama
    func logWater(amount: Int) {
        guard let uid = FirebaseAuth.Auth.auth().currentUser?.uid else {
            print("❌ Su loglaması için kullanıcı bulunamadı.")
            return
        }
        
        let db = Firestore.firestore()
        
        let logData: [String: Any] = [
            "amountML": amount,
            "timestamp": Timestamp(date: Date())
        ]
        
        db.collection("waterLogs")
            .document(uid)
            .collection("logs")
            .addDocument(data: logData) { error in
                if let error = error {
                    print("❌ Su log kaydı eklenemedi: \(error.localizedDescription)")
                } else {
                    print("💧 Su log kaydı Firestore'a eklendi: \(amount) ml")
                }
            }
    }

    
    
    // MARK: - FIRESTORE KULLANICI PROFİLİ YÜKLEME
    func loadUserProfile(uid: String, completion: @escaping (Bool) -> Void) {
        let db = Firestore.firestore()
        
        db.collection("users").document(uid).getDocument { snapshot, error in
            
            if let error = error {
                print("❌ Kullanıcı profili alınamadı: \(error.localizedDescription)")
                completion(false)
                return
            }
            
            guard let data = snapshot?.data() else {
                print("❌ Kullanıcı profili bulunamadı.")
                completion(false)
                return
            }
            
            // Firestore → HealthData eşleştirme
            DispatchQueue.main.async {
                
                if let name = data["fullName"] as? String {
                    self.userName = name
                }
                
                if let waterGoal = data["dailyWaterGoal"] as? Double {
                    self.dailyWaterGoalL = waterGoal / 1000.0   // ml → litre
                }
                
                if let stepGoal = data["dailyStepGoal"] as? Int {
                    self.dailyStepGoal = stepGoal
                }
                
                if let calorieGoal = data["dailyCalorieGoal"] as? Int {
                    self.dailyCalorieGoal = calorieGoal
                }
                
                if let weight = data["currentWeight"] as? Double {
                    self.currentWeight = weight
                }
                
                if let height = data["height"] as? Double {
                    self.heightInCm = height
                }
                
                print("✅ Firestore kullanıcı profili başarıyla yüklendi!")
                completion(true)
            }
        }
    }
}

