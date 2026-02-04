import SwiftUI


struct LoginView: View {
    @ObservedObject var dataManager = DataManager.shared
    @State private var email = ""
    @State private var password = ""
    @State private var navigateToHome = false
    @State private var showSignup = false
    @State private var fieldOffset: CGFloat = 50
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.themeBackground.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 30) {
                Spacer()
                
                // Logo Section
                VStack(spacing: 16) {
                    Image("S_Logo")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 100)
                        .cornerRadius(25)
                        .shadow(color: .themePrimary.opacity(0.2), radius: 10, x: 0, y: 5)
                    
                    Text("Sahayata")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.themePrimary)
                        .tracking(1)
                }
                .offset(y: fieldOffset == 0 ? 0 : -20) // Slight parallax
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: fieldOffset)
                
                Spacer().frame(height: 20)
                
                // Fields Container
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 16) {
                        TextField("Email", text: $email)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                        
                        SecureField("Password", text: $password)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                    }
                    .offset(y: fieldOffset)
                    .opacity(opacity)
                    
                    // Login Button
                    Button(action: {
                        if !email.isEmpty {
                            withAnimation {
                                let success = dataManager.login(email: email, password: password)
                            }
                        }
                    }) {
                        Text("Sign In")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.themePrimary)
                            .cornerRadius(12)
                            .shadow(color: .themePrimary.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .buttonStyle(SpringButtonStyle())
                    .offset(y: fieldOffset)
                    .opacity(opacity)
                }
                .padding(.horizontal, 30)
                
                if let error = dataManager.authError {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption.bold())
                        .padding(.top, 4)
                        .transition(.scale)
                }
                
                Spacer()
                
                // Footer
                VStack(spacing: 16) {
                    Button("Forgot Password?") { }
                        .foregroundColor(.themePrimary.opacity(0.8))
                        .font(.footnote)
                    
                    Button("Create Account") {
                        showSignup = true
                    }
                    .foregroundColor(.themePrimary)
                    .font(.footnote.bold())
                }
                .padding(.bottom, 40)
                .opacity(opacity)
            }
        }
        .onAppear {
            // Staggered Entrance
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                opacity = 1
                fieldOffset = 0
            }
        }
        .sheet(isPresented: $showSignup) {
            SignupView()
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
    }
}
