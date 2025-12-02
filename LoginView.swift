import SwiftUI
import FirebaseAuth

struct LoginView: View {
    
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false
    
    @State private var email = ""
    @State private var password = ""
    @State private var rememberMe = false
    @State private var loadedData: HealthData? = nil
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        
        NavigationStack {
            ZStack {
                VStack(spacing: 0) {
                    LinearGradient(
                        gradient: Gradient(colors: [Color.purple.opacity(0.7), Color("LightPurple")]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(height: 250)
                    
                    Spacer()
                }
                .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    
                    VStack(spacing: 8) {
                        Text("Hoş geldiniz!")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.purple)
                        Text("Giriş yapınız")
                            .font(.system(size: 20))
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 180)
                    
                    VStack(spacing: 20) {
                        // EMAIL
                        HStack {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(.purple)
                            
                            TextField("Email", text: $email)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                        }
                        .padding()
                        .background(Color.purple.opacity(0.2))
                        .cornerRadius(15)
                        
                        // PASSWORD
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.purple)
                            
                            SecureField("Şifre", text: $password)
                        }
                        .padding()
                        .background(Color.purple.opacity(0.2))
                        .cornerRadius(15)
                        
                        HStack {
                            Button { rememberMe.toggle() } label: {
                                HStack {
                                    Image(systemName: rememberMe ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(.purple)
                                    Text("Beni Hatırla")
                                        .foregroundColor(.gray)
                                }
                            }
                            Spacer()
                        }
                        
                        Button {
                            login()
                        } label: {
                            Text("Giriş Yap")
                                .font(.system(size: 18, weight: .bold))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.purple.opacity(0.6))
                                .foregroundColor(.white)
                                .cornerRadius(20)
                        }
                        .padding(.top, 15)
                        
                    }
                    .padding(.horizontal, 35)
                    
                }
            }
            // ⭐ GİRİŞ BAŞARILI → HOME AÇILIR
            .navigationDestination(isPresented: $isLoggedIn) {
                if let data = loadedData {
                    HomeView(data: data)
                }
            }
        }
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Firebase"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
        }
    }
    
    func login() {
        
        guard !email.isEmpty, !password.isEmpty else {
            alertMessage = "Lütfen e-posta ve şifreyi doldur."
            showAlert = true
            return
        }
        
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            
            if let error = error {
                alertMessage = "Giriş başarısız: \(error.localizedDescription)"
                showAlert = true
                return
            }
            
            guard let uid = result?.user.uid else { return }
            
            let data = HealthData()
            data.loadUserProfile(uid: uid) { success in
                if success {
                    self.loadedData = data
                    self.isLoggedIn = true   // ⭐ OTOMATİK GİRİŞ YAPILDI
                } else {
                    alertMessage = "Kullanıcı verileri yüklenemedi."
                    showAlert = true
                }
            }
        }
        DispatchQueue.main.async{
            self.isLoggedIn = true
        }
    }
}

#Preview {
    LoginView()
}

