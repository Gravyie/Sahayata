import SwiftUI
import UIKit
import MapKit

struct DetailView: View {
    let post: PostItem
    @ObservedObject var dataManager = DataManager.shared
    @Environment(\.presentationMode) var presentationMode
    @State private var showHandshake = false
    
    // Live binding to catch status updates
    var currentPost: PostItem {
        dataManager.posts.first(where: { $0.id == post.id }) ?? post
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Large Header Image
                ZStack(alignment: .topLeading) {
                    if let imageName = currentPost.imageUrl, UIImage(named: imageName) != nil {
                        Image(imageName)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 350)
                            .clipped()
                    } else {
                        Rectangle()
                            .fill(Color.themeBackground)
                            .frame(height: 350)
                            .overlay(
                                Image(systemName: currentPost.category.icon)
                                    .font(.system(size: 80))
                                    .foregroundColor(.themePrimary.opacity(0.3))
                            )
                    }
                    
                    // Gradient Overlay
                    LinearGradient(gradient: Gradient(colors: [.themePrimary.opacity(0.6), .clear]), startPoint: .top, endPoint: .center)
                        .frame(height: 150)
                    
                    // Back Button
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "arrow.left.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.white)
                            .padding()
                            .shadow(radius: 4)
                    }
                    .padding(.top, 60)
                    .padding(.leading, 8)
                }
                
                VStack(alignment: .leading, spacing: 24) {
                    // Header Info
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            // Status Badge
                            Text(currentPost.status.rawValue.uppercased())
                                .font(.caption.bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(currentPost.status.color)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                            
                            if currentPost.type == .need {
                                Text(currentPost.urgency.rawValue)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(currentPost.urgency.color)
                                    .cornerRadius(12)
                            } else {
                                Text("DONATION")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(.themePrimary)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Color.themeSecondary)
                                    .cornerRadius(12)
                            }
                            
                            Spacer()
                            
                            HStack {
                                Image(systemName: "mappin.and.ellipse")
                                Text("\(String(format: "%.1f", currentPost.distance)) km away")
                            }
                            .font(.subheadline.bold())
                            .foregroundColor(.gray)
                        }
                        
                        Text(currentPost.title)
                            .font(.system(size: 32, weight: .bold, design: .serif))
                            .foregroundColor(.themePrimary)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Text(currentPost.category.rawValue.uppercased())
                            .font(.caption.bold())
                            .foregroundColor(.themeSecondary)
                            .tracking(1)
                    }
                    
                    Divider()
                    
                    // Description
                    VStack(alignment: .leading, spacing: 12) {
                        Text(currentPost.type == .need ? "SITUATION" : "CONDITION")
                            .font(.caption.bold())
                            .foregroundColor(.gray)
                        
                        if let condition = currentPost.condition, currentPost.type == .donation {
                            Text(condition)
                                .font(.headline)
                                .foregroundColor(.themePrimary)
                        }
                        
                        Text(currentPost.description)
                            .font(.body)
                            .foregroundColor(.textPrimary)
                            .lineSpacing(6)
                        
                        if currentPost.status == .accepted {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.themeSecondary)
                                Text("Accepted by \(currentPost.acceptedByName ?? "Someone")")
                                    .font(.headline)
                                    .foregroundColor(.themeSecondary)
                            }
                            .padding(.top, 8)
                        }
                    }
                    
                    // Map Snippet
                    VStack(alignment: .leading, spacing: 12) {
                        Text("LOCATION")
                            .font(.caption.bold())
                            .foregroundColor(.gray)
                        
                        Map(coordinateRegion: .constant(MKCoordinateRegion(
                            center: currentPost.location.clLocationCoordinate2D,
                            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                        )), interactionModes: [])
                        .frame(height: 150)
                        .cornerRadius(20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.black.opacity(0.1), lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.05), radius: 5)
                    }
                    
                    Spacer(minLength: 40)
                    
                    // Action Button
                    if currentPost.status == .open {
                        Button(action: {
                            withAnimation {
                                dataManager.acceptPost(postId: currentPost.id)
                            }
                        }) {
                            Text(currentPost.type == .need ? "Accept Request" : "Claim Donation")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.themePrimary)
                                .cornerRadius(15)
                                .shadow(color: .themePrimary.opacity(0.3), radius: 10, y: 5)
                        }
                        .buttonStyle(SpringButtonStyle())
                    } else if currentPost.status == .accepted {
                        if currentPost.acceptedByUserId == dataManager.currentUser?.id {
                            Button(action: {
                                showHandshake = true
                            }) {
                                HStack {
                                    Image(systemName: "qrcode.viewfinder")
                                    Text("Verify Handshake")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.themeSecondary)
                                .cornerRadius(15)
                                .shadow(color: .themeSecondary.opacity(0.3), radius: 10, y: 5)
                            }
                            .buttonStyle(SpringButtonStyle())
                        } else {
                            Button(action: {}) {
                                Text("Accepted by \(currentPost.acceptedByName ?? "Someone")")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.gray)
                                    .cornerRadius(15)
                            }
                            .disabled(true)
                        }
                    } else {
                        Button(action: {}) {
                            Text("Completed")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.gray)
                                .cornerRadius(15)
                        }
                        .disabled(true)
                    }
                }
                .padding()
            }
        }
        .background(Color.themeBackground.edgesIgnoringSafeArea(.all))
        .edgesIgnoringSafeArea(.top)
        .navigationBarHidden(true)
        .sheet(isPresented: $showHandshake) {
            HandshakeView(post: currentPost)
        }
    }
}

// Preview
struct DetailView_Previews: PreviewProvider {
    static var previews: some View {
        DetailView(post: MockData.samplePosts[0])
    }
}
