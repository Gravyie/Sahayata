import SwiftUI
import MapKit

struct MapPageView: View {
    @ObservedObject var dataManager = DataManager.shared
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 28.6139, longitude: 77.2090), // New Delhi
        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
    )
    @State private var selectedPost: PostItem? = nil
    @State private var selectedCategory: NeedCategory? = nil // Nil = All
    
    var filteredPosts: [PostItem] {
        guard let category = selectedCategory else { return dataManager.posts }
        return dataManager.posts.filter { $0.category == category }
    }
    
    var body: some View {
        NavigationView { // Added NavigationView wrapper
            ZStack(alignment: .top) {
                // Full Screen Map
                Map(coordinateRegion: $region, showsUserLocation: true, annotationItems: filteredPosts) { post in
                    MapAnnotation(coordinate: post.location.clLocationCoordinate2D) {
                        Button(action: {
                            withAnimation {
                                selectedPost = post
                            }
                        }) {
                            ZStack {
                                Circle()
                                    .fill(Color.black)
                                    .frame(width: 40, height: 40)
                                
                                Image(systemName: post.category.icon)
                                    .foregroundColor(.white)
                                    .font(.system(size: 18, weight: .bold))
                                
                                Circle()
                                    .stroke(Color.white, lineWidth: 2)
                                    .frame(width: 40, height: 40)
                            }
                            .scaleEffect(selectedPost?.id == post.id ? 1.2 : 1.0)
                            .shadow(radius: 4)
                        }
                    }
                }
                .saturation(0) // Greyscale Effect
                .edgesIgnoringSafeArea(.all)
                .onAppear {
                    // Center on user if available
                    if let userLoc = LocationManager.shared.userLocation {
                       region.center = userLoc.coordinate
                    }
                }
                
                // My Location Button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: {
                            if let userLoc = LocationManager.shared.userLocation {
                                withAnimation {
                                    region.center = userLoc.coordinate
                                    region.span = MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                                }
                            }
                        }) {
                            Image(systemName: "location.fill")
                                .font(.title2)
                                .padding()
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(radius: 4)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, selectedPost == nil ? 100 : 320) // Adjust based on card
                    }
                }
                
                // Category Filters (Top)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterPill(title: "All", isSelected: selectedCategory == nil) {
                            withAnimation { selectedCategory = nil }
                        }
                        ForEach(NeedCategory.allCases, id: \.self) { category in
                            FilterPill(title: category.rawValue, isSelected: selectedCategory == category) {
                                withAnimation { selectedCategory = category }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 50) // Safe Area
                }
                
                // Floating Detail Card (Bottom)
                if let post = selectedPost {
                    VStack(spacing: 0) {
                        Spacer()
                        VStack(spacing: 16) {
                            HStack {
                                ZStack {
                                    Circle()
                                        .fill(Color.gray.opacity(0.1))
                                        .frame(width: 50, height: 50)
                                    Image(systemName: post.category.icon)
                                        .font(.title2)
                                        .foregroundColor(.black)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(post.title)
                                        .font(.headline)
                                        .foregroundColor(.black)
                                        .lineLimit(1)
                                    
                                    Text("\(String(format: "%.1f", post.distance)) km away • \(post.category.rawValue)")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                Spacer()
                                
                                // Navigation Arrow
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.title)
                                    .foregroundColor(.black)
                            }
                            
                            Divider()
                            
                            if post.type == .need {
                                HStack {
                                    Text("Urgency:")
                                        .font(.caption.bold())
                                        .foregroundColor(.gray)
                                    Text(post.urgency.rawValue)
                                        .font(.caption.bold())
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(post.urgency.color)
                                        .foregroundColor(.white)
                                        .cornerRadius(6)
                                    Spacer()
                                }
                            }
                            
                            NavigationLink(destination: DetailView(post: post)) {
                                Text("View Full Details")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Color.black)
                                    .cornerRadius(12)
                            }
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(color: Color.black.opacity(0.15), radius: 20, x: 0, y: 10)
                        .padding()
                        .padding(.bottom, 80) // Add padding for TabBar
                    }
                    .transition(.move(edge: .bottom))
                    .animation(.spring(), value: selectedPost != nil)
                    .zIndex(1) // Ensure above filters
                }
            }
            .navigationBarHidden(true) // Hide navbar since map is full screen
        }
    }
}

struct FilterPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(isSelected ? .white : .black)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(isSelected ? Color.black : Color.white)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.black.opacity(0.2), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
    }
}

struct MapPageView_Previews: PreviewProvider {
    static var previews: some View {
        MapPageView()
    }
}
