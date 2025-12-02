//
//  BitirmeProjesiApp.swift
//  BitirmeProjesi
//
//  Created by ZEYNEP ÇELİK on 10.10.2025.
//

import SwiftUI
import FirebaseCore
import Firebase

@main
struct BitirmesonApp: App {
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false

    
    init() {
            FirebaseApp.configure()
        }
    
    var body: some Scene {
        WindowGroup {
            if isLoggedIn {
                HomeView(data:  HealthData())
                    } else {
                        RegisterView()
                    }
        }
    }
}

