import SwiftUI

struct ContentView: View {
    @ObservedObject var dataManager = DataManager.shared
    @State private var isGameOn = false // True after Launch
    
    var body: some View {
        ZStack {
            if !isGameOn {
                LaunchView(isActive: $isGameOn)
                    .zIndex(2) // Topmost
            } else {
                if dataManager.isAuthenticated {
                    MainAppView()
                        .transition(.opacity)
                } else {
                    LoginView()
                        .transition(.move(edge: .bottom))
                }
            }
        }
        .background(Color.themeBackground.edgesIgnoringSafeArea(.all))
    }
}

struct MainAppView: View {
    @State private var selectedTab: Tab = .home
    
    init() {
        // Hide native TabBar
        UITabBar.appearance().isHidden = true
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Content
            Group {
                switch selectedTab {
                case .home:
                    HomeFeedView()
                case .map:
                    MapPageView()
                case .post:
                    PostPageView()
                case .profile:
                    ProfileImpactView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Custom Tab Bar
            CustomTabBar(selectedTab: $selectedTab)
        }
        .edgesIgnoringSafeArea(.bottom) // Allow tab bar to sit at the bottom
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
