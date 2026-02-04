import SwiftUI

struct LaunchView: View {
    @Binding var isActive: Bool
    
    @State private var scale: CGFloat = 0.1
    @State private var opacity: Double = 0.0
    @State private var seedY: CGFloat = 0
    @State private var isBloom: Bool = false
    
    var body: some View {
        ZStack {
            Color.themePrimary
                .edgesIgnoringSafeArea(.all)
            
            VStack {
                if !isBloom {
                    // Stage 1: The Seed
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.themeSecondary)
                        .offset(y: seedY)
                        .scaleEffect(scale)
                } else {
                    // Stage 2: The Bloom (Logo)
                    VStack(spacing: 0) {
                        Image("S_Logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 100, height: 100)
                            .shadow(color: .themeSecondary.opacity(0.5), radius: 20, x: 0, y: 0)
                        
                        Text("Sahayata")
                            .font(.largeTitle.bold())
                            .foregroundColor(.white)
                            .padding(.top, 16)
                            .opacity(opacity)
                    }
                    .scaleEffect(scale)
                }
            }
        }
        .onAppear {
            // Animation Sequence
            
            // 1. Seed Pop
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                scale = 1.0
                seedY = -20
            }
            
            // 2. Bloom into Logo
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                    isBloom = true
                    scale = 1.2
                    opacity = 1.0
                }
            }
            
            // 3. Transition to App
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation(.easeOut(duration: 0.5)) {
                    isActive = true
                }
            }
        }
    }
}

// Preview
struct LaunchView_Previews: PreviewProvider {
    static var previews: some View {
        LaunchView(isActive: .constant(false))
    }
}
