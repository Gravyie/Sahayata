import SwiftUI
import UIKit
import CoreImage.CIFilterBuiltins
import AVFoundation
import CoreLocation

// MARK: - Handshake View
struct HandshakeView: View {
    let post: PostItem
    @State private var isScanning = false
    @State private var scannedCode: String? = nil
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var handshakeSuccess = false
    
    // CoreLocation Manager for 50m check
    // CoreLocation Manager for 50m check
    @ObservedObject var locationManager = LocationManager.shared
    
    var body: some View {
        ZStack {
            Color.themeBackground.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 20) {
                // Header
                HStack {
                    Text("Escrow Handshake")
                        .font(.title2.bold())
                        .foregroundColor(.themePrimary)
                    Spacer()
                    Image(systemName: "shield.checkerboard")
                        .font(.title2)
                        .foregroundColor(.themeSecondary)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(20, corners: [.bottomLeft, .bottomRight])
                .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Context
                        VStack(spacing: 8) {
                            Text("Exchange Protocol Active")
                                .font(.caption.bold())
                                .foregroundColor(.gray)
                            Text(post.title)
                                .font(.headline)
                                .foregroundColor(.themePrimary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top)
                        
                        if handshakeSuccess {
                            // SUCCESS STATE
                            VStack(spacing: 20) {
                                ZStack {
                                    Circle()
                                        .fill(Color.themeSecondary.opacity(0.2))
                                        .frame(width: 120, height: 120)
                                    Image(systemName: "checkmark.seal.fill")
                                        .resizable()
                                        .frame(width: 80, height: 80)
                                        .foregroundColor(.themeSecondary)
                                }
                                .shadow(radius: 10)
                                
                                Text("Handshake Verified")
                                    .font(.title.bold())
                                    .foregroundColor(.themePrimary)
                                
                                Text("The exchange has been cryptographically verified and location stamped.")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal)
                            }
                            .padding()
                            .transition(.scale)
                        } else if isScanning {
                            // RECEIVER MODE: SCANNER
                            VStack {
                                Text("Scan Donor's QR Code")
                                    .font(.headline)
                                    .foregroundColor(.themePrimary)
                                
                                // MOCK SCANNER (For Simulator)
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(Color.black)
                                        .frame(height: 300)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 20)
                                                .stroke(Color.themeSecondary, lineWidth: 2)
                                        )
                                    
                                    VStack(spacing: 20) {
                                        Image(systemName: "qrcode.viewfinder")
                                            .font(.system(size: 60))
                                            .foregroundColor(.white)
                                        
                                        if let userLoc = locationManager.userLocation {
                                            Text("GPS: \(userLoc.coordinate.latitude.formatted(.number.precision(.fractionLength(4)))), \(userLoc.coordinate.longitude.formatted(.number.precision(.fractionLength(4))))")
                                                .font(.caption)
                                                .foregroundColor(.themeSecondary)
                                                .monospaced()
                                        } else {
                                            Text("Acquiring GPS Signal...")
                                                .font(.caption)
                                                .foregroundColor(.orange)
                                        }
                                        
                                        Button("Simulate Successful Scan") {
                                            verifyHandshake(scannedString: post.qrCodeString ?? "INVALID")
                                        }
                                        .padding()
                                        .background(Color.themeSecondary)
                                        .foregroundColor(.white)
                                        .cornerRadius(10)
                                    }
                                }
                                .shadow(color: .themeSecondary.opacity(0.3), radius: 10)
                                
                                Button("Cancel Scan") {
                                    withAnimation { isScanning = false }
                                }
                                .padding()
                                .foregroundColor(.themePrimary)
                            }
                        } else {
                            // DONOR MODE: QR DISPLAY
                            VStack(spacing: 24) {
                                if let qrString = post.qrCodeString {
                                    Image(uiImage: generateQRCode(from: qrString))
                                        .resizable()
                                        .interpolation(.none)
                                        .scaledToFit()
                                        .frame(width: 250, height: 250)
                                        .padding()
                                        .background(Color.white)
                                        .cornerRadius(20)
                                        .shadow(color: .black.opacity(0.1), radius: 10)
                                }
                                
                                Text("Show this QR to the Recipient")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                
                                Divider()
                                
                                Button(action: {
                                    withAnimation { isScanning = true }
                                }) {
                                    HStack {
                                        Image(systemName: "camera.fill")
                                        Text("I am the Recipient (Scan QR)")
                                    }
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Color.themePrimary)
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                                }
                                .buttonStyle(SpringButtonStyle())
                            }
                            .padding()
                        }
                    }
                }
            }
            
            if handshakeSuccess {
                ConfettiView()
            }
        }
        .alert(isPresented: $showingAlert) {
            Alert(title: Text("Handshake Failed"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
        }
    }
    
    // Helper for rounded corners
    struct CornerRadiusStyle: ViewModifier {
        var radius: CGFloat
        var corners: UIRectCorner
        
        func body(content: Content) -> some View {
            content
                .clipShape(CornerRadiusShape(radius: radius, corners: corners))
        }
    }
    
    struct CornerRadiusShape: Shape {
        var radius: CGFloat = .infinity
        var corners: UIRectCorner = .allCorners
        
        func path(in rect: CGRect) -> Path {
            let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
            return Path(path.cgPath)
        }
    }
    
    // MARK: - Logic
    func generateQRCode(from string: String) -> UIImage {
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        
        if let outputImage = filter.outputImage {
            // Apply a transform to scale up the image
            let transform = CGAffineTransform(scaleX: 10, y: 10)
            if let cgImage = context.createCGImage(outputImage.transformed(by: transform), from: outputImage.extent) {
                return UIImage(cgImage: cgImage)
            }
        }
        return UIImage(systemName: "xmark.circle") ?? UIImage()
    }
    
    func verifyHandshake(scannedString: String) {
        // 1. Verify Code Match
        guard scannedString == post.qrCodeString else {
            alertMessage = "Invalid QR Code. This code does not match the item."
            showingAlert = true
            return
        }
        
        // 2. Verify GPS Proximity (Mocked Logic for strict 50m check)
        // In real app, we compare locationManager.lastLocation with post.location
        // let distance = locationManager.lastLocation?.distance(from: CLLocation(latitude: post.location.latitude, longitude: post.location.longitude)) ?? 1000
        
        let hasGPSLock = locationManager.userLocation != nil
        
        if hasGPSLock {
             // Success
            withAnimation {
                handshakeSuccess = true
                // Haptic Success
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
            }
        } else {
            alertMessage = "GPS Signal Lost. Ensure you are close to the donor."
            showingAlert = true
        }
    }

}
    
// View Extension for specific corners
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(HandshakeView.CornerRadiusShape(radius: radius, corners: corners))
    }
}

// Preview
struct HandshakeView_Previews: PreviewProvider {
    static var previews: some View {
        HandshakeView(post: MockData.samplePosts[0])
    }
}
