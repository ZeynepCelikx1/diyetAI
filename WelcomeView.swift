import SwiftUI

struct WelcomeView: View {
    
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false
    @State private var showRegister = false
    @State private var showLogin = false
    
    var body: some View {
        
      
        if isLoggedIn {
            CategorySelectionView()
        } else {
            
            ZStack {
                GeometryReader { geometry in
                    Image("background")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width * 1.1,
                                                   height: geometry.size.height)
                }
                
                VStack {
                    Spacer()
                    
                    Text("DiyetAI ile Fit ve Sağlıklı!")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.bottom, 40)
                    
                    VStack(spacing: 16) {
                        
                        Button {
                            showRegister = true
                        } label: {
                            Text("Kaydol ve Başla")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white.opacity(0.6))
                                .foregroundColor(.blue)
                                .cornerRadius(12)
                        }
                        .fullScreenCover(isPresented: $showRegister) {
                            RegisterView()
                        }
                        
                        HStack {
                            Text("Hesabın var mı?")
                                .foregroundColor(.white)
                            
                            Button {
                                showLogin = true
                            } label: {
                                Text("Giriş Yap")
                                    .foregroundColor(.green)
                                    .shadow(radius: 2)
                            }
                            .fullScreenCover(isPresented: $showLogin) {
                                LoginView()
                            }
                        }
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 100)
                }
            }
        }
    }
}

#Preview {
    WelcomeView()
}

