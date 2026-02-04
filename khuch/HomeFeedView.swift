import SwiftUI
import UIKit

struct HomeFeedView: View {
    @ObservedObject var dataManager = DataManager.shared
    @State private var selectedCategory: NeedCategory? = nil
    @State private var isLoading = true
    @State private var showDetail = false
    @State private var selectedPost: PostItem? = nil
    
    var filteredPosts: [PostItem] {
        if let category = selectedCategory {
            return dataManager.posts.filter { $0.category == category }
        } else {
            return dataManager.posts
        }
    }
    
    var body: some View {
        ZStack {
            // Background
            Color.themeBackground.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 0) {
                // Header
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Good Morning,")
                            .font(.subheadline)
                            .foregroundColor(.themePrimary.opacity(0.7))
                        Text(dataManager.currentUser?.name ?? "Guest")
                            .font(.system(size: 28, weight: .bold, design: .serif))
                            .foregroundColor(.themePrimary)
                    }
                    
                    Spacer()
                    
                    // Impact Pill
                    HStack(spacing: 6) {
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.themeSecondary)
                        Text("\(dataManager.currentUser?.livesImpacted ?? 0)")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.themePrimary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.white)
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                }
                .padding(.horizontal)
                .padding(.top, 60) // Safe Area
                .padding(.bottom, 20)
                
                // Category Picker
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        CategoryPill(title: "All", isSelected: selectedCategory == nil) {
                            withAnimation { selectedCategory = nil }
                        }
                        
                        ForEach(NeedCategory.allCases, id: \.self) { category in
                            CategoryPill(title: category.rawValue, isSelected: selectedCategory == category) {
                                withAnimation { selectedCategory = category }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                }
                
                // Feed
                ScrollView {
                    LazyVStack(spacing: 24) {
                        if isLoading {
                            ForEach(0..<3, id: \.self) { _ in
                                PostCard(post: MockData.samplePosts[0])
                                    .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0)) // Shimmer fix
                                    .skeleton(isLoading: true)
                            }
                        } else {
                            ForEach(filteredPosts) { post in
                                Button(action: {
                                    selectedPost = post
                                    showDetail = true
                                }) {
                                    PostCard(post: post)
                                }
                                .buttonStyle(SpringButtonStyle())
                            }
                        }
                    }
                    .padding()
                    .padding(.bottom, 100) // TabBar Spacer
                }
            }
        }
        .sheet(item: $selectedPost) { post in
            DetailView(post: post)
        }
        .onAppear {
            // Simulate network fetch
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation { isLoading = false }
            }
        }
    }
}

struct CategoryPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(isSelected ? .white : .themePrimary)
                .padding(.vertical, 10)
                .padding(.horizontal, 22)
                .background(isSelected ? Color.themePrimary : Color.white)
                .clipShape(Capsule())
                .shadow(color: isSelected ? .themePrimary.opacity(0.3) : .black.opacity(0.05), radius: 5, x: 0, y: 3)
                .overlay(
                   Capsule()
                    .stroke(Color.themePrimary.opacity(0.1), lineWidth: isSelected ? 0 : 1)
                )
        }
    }
}

struct PostCard: View {
    let post: PostItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image Area
            ZStack(alignment: .topTrailing) {
                if let imageName = post.imageUrl, UIImage(named: imageName) != nil {
                    Image(imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 200)
                        .clipped()
                } else {
                    ZStack {
                        Color.themeBackground
                        Image(systemName: post.category.icon)
                            .font(.system(size: 50))
                            .foregroundColor(.themePrimary.opacity(0.2))
                    }
                    .frame(height: 200)
                }
                
                // Badge
                Text(post.type == .need ? post.urgency.rawValue : "DONATION")
                    .font(.caption.bold())
                    .foregroundColor(post.type == .need ? .white : .themePrimary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(post.type == .need ? post.urgency.color : Color.themeSecondary)
                    .cornerRadius(8)
                    .padding(12)
            }
            .frame(maxWidth: .infinity)
            
            // Content
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(post.category.rawValue.uppercased())
                        .font(.caption.bold())
                        .foregroundColor(.themeSecondary)
                        .tracking(1)
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "location.fill")
                            .font(.caption)
                        Text(String(format: "%.1f km", post.distance))
                            .font(.caption.bold())
                    }
                    .foregroundColor(.gray)
                }
                
                Text(post.title)
                    .font(.title3.bold())
                    .foregroundColor(.themePrimary)
                    .lineLimit(2)
                
                if !post.description.isEmpty {
                    Text(post.description)
                        .font(.footnote)
                        .foregroundColor(.gray)
                        .lineLimit(2)
                }
            }
            .padding(20)
            .background(Color.white.opacity(0.6)) // Semi-transparent text area
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .glassCard() // Apply Glassmorphism Wrapper
    }
}

struct HomeFeedView_Previews: PreviewProvider {
    static var previews: some View {
        HomeFeedView()
    }
}
