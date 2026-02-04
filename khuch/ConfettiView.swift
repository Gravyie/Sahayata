import SwiftUI

struct ConfettiView: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            ForEach(0..<50) { i in
                ConfettiPiece(animate: $animate, index: i)
            }
        }
        .onAppear {
            animate = true
        }
    }
}

struct ConfettiPiece: View {
    @Binding var animate: Bool
    let index: Int
    
    // Random Properties
    let colors: [Color] = [.themeSecondary, .themeAccent, .themePrimary, .white, .cyan]
    @State private var xStart: CGFloat = CGFloat.random(in: -20...20)
    @State private var xEnd: CGFloat = CGFloat.random(in: -150...150)
    @State private var yEnd: CGFloat = CGFloat.random(in: -300...50) // Fall down
    @State private var rotation: Double = Double.random(in: 0...360)
    
    var body: some View {
        Circle() // Or Rectangle
            .fill(colors.randomElement()!)
            .frame(width: 8, height: 8)
            .offset(x: animate ? xEnd : 0, y: animate ? yEnd : 0) // Burst out/down
            .opacity(animate ? 0 : 1)
            .rotationEffect(.degrees(animate ? rotation : 0))
            .animation(
                Animation.easeOut(duration: Double.random(in: 1.0...2.0))
                    .delay(Double.random(in: 0.0...0.2)),
                value: animate
            )
    }
}
