import SwiftUI

struct ProfileImpactView: View {
    @ObservedObject var dataManager = DataManager.shared
    @State private var selectedTab: ProfileTab = .dashboard
    
    enum ProfileTab: String, CaseIterable {
        case dashboard = "Dashboard"
        case myNeeds = "Requests"
        case myImpact = "Impact"
    }
    
    // Derived safe user accessor
    var user: User {
        dataManager.currentUser ?? MockData.users[0]
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Fixed Header
                HStack {
                    VStack(alignment: .leading) {
                        Text(user.name)
                            .font(.title2.bold())
                        Text(user.role.uppercased())
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.black)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    Spacer()
                    Button(action: { dataManager.logout() }) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .foregroundColor(.red)
                    }
                }
                .padding()
                .background(Color.white)
                
                // Tabs
                HStack(spacing: 0) {
                    ForEach(ProfileTab.allCases, id: \.self) { tab in
                        Button(action: { withAnimation { selectedTab = tab } }) {
                            VStack(spacing: 12) {
                                Text(tab.rawValue)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(selectedTab == tab ? .primary : .secondary)
                                
                                Capsule()
                                    .fill(selectedTab == tab ? Color.black : Color.clear)
                                    .frame(height: 3)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.top, 10)
                .background(Color.white)
                
                // Content
                ScrollView {
                    VStack(spacing: 24) {
                        switch selectedTab {
                        case .dashboard:
                            DashboardView(user: user)
                        case .myNeeds:
                            PostHistoryList(posts: dataManager.myRequests, emptyMessage: "You haven't posted any needs yet.")
                        case .myImpact:
                            PostHistoryList(posts: dataManager.myAcceptedTasks, emptyMessage: "You haven't accepted any tasks yet.")
                        }
                    }
                    .padding(.top, 20)
                }
                .background(Color(UIColor.systemGroupedBackground))
            }
            .navigationBarHidden(true)
        }
    }
}

// Subview: Dashboard
struct DashboardView: View {
    let user: User
    
    var body: some View {
        VStack(spacing: 24) {
            // Impact Score
            VStack(spacing: 16) {
                HStack {
                    Image(systemName: "applelogo") // Just for vibe, or use app logo
                        .foregroundColor(.white)
                        .font(.title3)
                    Spacer()
                    Text("IMPACT CARD")
                        .font(.caption.smallCaps())
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("IMPACT SCORE")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Text("\(user.livesImpacted * 10)")
                            .font(.system(size: 48, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    Spacer()
                    
                    Text("Top 5%")
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.2))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
            }
            .padding(24)
            .frame(height: 220)
            .background(
                LinearGradient(gradient: Gradient(colors: [Color.black, Color(UIColor.darkGray)]), startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .cornerRadius(24)
            .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: 10)
            .padding(.horizontal)
            
            // Stats Grid
            VStack(alignment: .leading, spacing: 12) {
                Text("Lifetime Stats")
                    .font(.headline)
                    .padding(.horizontal)
                
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    StatBox(title: "Lives Impacted", value: "\(user.livesImpacted)", icon: "heart.fill")
                    StatBox(title: "Donations", value: "\(user.donationsVerified)", icon: "cube.box.fill")
                    StatBox(title: "Vol. Hours", value: "\(user.volunteerHours)", icon: "clock.fill")
                    StatBox(title: "Badges", value: "3", icon: "rosette")
                }

                .padding(.horizontal)
            }
            
            // Compliance & Tools
            VStack(alignment: .leading, spacing: 12) {
                Text("Compliance & Tools")
                    .font(.headline)
                    .padding(.horizontal)
                
                NavigationLink(destination: TaxVaultView()) {
                    HStack {
                        ZStack {
                            Circle()
                                .fill(Color.black)
                                .frame(width: 40, height: 40)
                            Image(systemName: "doc.text.fill")
                                .foregroundColor(.white)
                        }
                        
                        VStack(alignment: .leading) {
                            Text("Tax Certificates")
                                .font(.headline)
                                .foregroundColor(.primary)
                            Text("Form 10BE & 80G Exemptions")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.gray)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.gray.opacity(0.1), lineWidth: 1)
                    )
                }
                .padding(.horizontal)
            }
            .padding(.bottom, 40)
        }
    }
}

// Subview: History List
struct PostHistoryList: View {
    let posts: [PostItem]
    let emptyMessage: String
    
    var body: some View {
        if posts.isEmpty {
            VStack(spacing: 16) {
                Image(systemName: "doc.text.magnifyingglass")
                    .font(.largeTitle)
                    .foregroundColor(.gray)
                Text(emptyMessage)
                    .foregroundColor(.gray)
            }
            .padding(.top, 50)
        } else {
            LazyVStack(spacing: 16) {
                ForEach(posts) { post in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(post.title)
                                .font(.headline)
                            Text(post.timestamp.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        StatusPill(status: post.status)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
                    .padding(.horizontal)
                }
            }
        }
    }
}

struct StatusPill: View {
    let status: PostStatus
    
    var body: some View {
        Text(status.rawValue.uppercased())
            .font(.caption.bold())
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(status.color.opacity(0.2))
            .foregroundColor(status.color)
            .cornerRadius(6)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(status.color, lineWidth: 1)
            )
    }
}

struct StatBox: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.black)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title2.bold())
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.1), lineWidth: 1)
        )
    }
}

struct ProfileImpactView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileImpactView()
    }
}
