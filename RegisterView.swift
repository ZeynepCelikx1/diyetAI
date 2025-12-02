import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct RegisterView: View {
    
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false
    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var isPasswordVisible = false
    @State private var rememberMe = false
    
    var body: some View {
        
        NavigationStack {
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                VStack(spacing: 25) {
                    
                    VStack(spacing: 8) {
                        Text("Register")
                            .font(.largeTitle)
                            .fontWeight(.semibold)
                            .foregroundColor(.purple)
                        
                        Text("Create your new account")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 20)
                    
                    HStack {
                        Image(systemName: "person.fill")
                            .foregroundColor(.purple)
                        TextField("Full Name", text: $fullName)
                    }
                    .padding()
                    .background(Color.purple.opacity(0.2))
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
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
                    .padding(.horizontal)
                    
                    // PASSWORD
                    HStack {
                        Image(systemName: "lock.fill")
                            .foregroundColor(.purple)
                        
                        if isPasswordVisible {
                            TextField("Password", text: $password)
                        } else {
                            SecureField("Password", text: $password)
                        }
                        
                        Button {
                            isPasswordVisible.toggle()
                        } label: {
                            Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                                .foregroundColor(.purple)
                        }
                    }
                    .padding()
                    .background(Color.purple.opacity(0.2))
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    // REGISTER BUTTON
                    Button {
                        registerUser()
                    } label: {
                        Text("Register")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.purple)
                            .cornerRadius(25)
                            .padding(.horizontal)
                    }
                    .padding(.top, 10)
                    
                    HStack {
                        Button { rememberMe.toggle() } label: {
                            HStack {
                                Image(systemName: rememberMe ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(.purple)
                                Text("Remember Me")
                                    .foregroundColor(.gray)
                            }
                        }
                        Spacer()
                    }
                    .font(.footnote)
                    .padding(.horizontal)
                    
                    Spacer()
                }
                .padding(.top)
            }
            // ❤️ CategorySelectionView artık otomatik geçişe gerek kalmadı
            .navigationDestination(isPresented: $isLoggedIn) {
                CategorySelectionView()
            }
        }
    }
    
    func registerUser() {
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                print("Kayıt hatası: \(error.localizedDescription)")
                return
            }
            
            guard let uid = result?.user.uid else { return }
            
            let db = Firestore.firestore()
            let userData: [String: Any] = [
                "uid": uid,
                "fullName": fullName,
                "email": email,
                "createdAt": Timestamp(date: Date())
            ]
            
            db.collection("users").document(uid).setData(userData) { error in
                if let error = error {
                    print("Firestore kayıt hatası: \(error.localizedDescription)")
                } else {
                    print("Kullanıcı Firestore'a başarıyla kaydedildi!")
                    
                    // ⭐ KAYIT BAŞARILI → OTOMATİK GİRİŞ YAPILDI → UYGULAMA AÇILSIN
                    
                    
                }
            }
        }
        DispatchQueue.main.async{
            self.isLoggedIn = true
        }
    }
}

#Preview {
    RegisterView()
}

