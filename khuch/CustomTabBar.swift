import SwiftUI
import UIKit

enum Tab: String, CaseIterable {
    case home = "house"
    case map = "map"
    case post = "plus.circle.fill"
    case profile = "person"
}

struct CustomTabBar: View {
    @Binding var selectedTab: Tab
    
    var body: some View {
        HStack {
            ForEach(Tab.allCases, id: \.self) { tab in
                Spacer()
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        selectedTab = tab
                    }
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: tab.rawValue)
                            .font(.system(size: 24, weight: selectedTab == tab ? .bold : .medium))
                            .scaleEffect(selectedTab == tab ? 1.25 : 1.0)
                            .foregroundColor(selectedTab == tab ? .themePrimary : .gray.opacity(0.8))
                        
                        // Sliding Indicator
                        if selectedTab == tab {
                            Capsule()
                                .fill(Color.themePrimary)
                                .frame(width: 4, height: 4)
                                .matchedGeometryEffect(id: "TabIndicator", in: namespace)
                        } else {
                            Circle()
                                .fill(Color.clear)
                                .frame(width: 4, height: 4)
                        }
                    }
                }
                Spacer()
            }
        }
        .padding(.vertical, 16)
        .padding(.bottom, 20) // Safe Area
        .background(Material.ultraThin) // Glassmorphism
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        .padding(.horizontal)
    }
    
    @Namespace private var namespace
}

struct CustomTabBar_Previews: PreviewProvider {
    static var previews: some View {
        CustomTabBar(selectedTab: .constant(.home))
            .previewLayout(.sizeThatFits)
            .padding()
            .background(Color.themeBackground)
    }
}
