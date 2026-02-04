import Foundation
import Combine
import CoreLocation

class DataManager: ObservableObject {
    static let shared = DataManager()
    
    @Published var currentUser: User? = nil
    @Published var authError: String? = nil
    @Published var isAuthenticated: Bool = false
    
    // Unified list for both Needs and Donations
    @Published var posts: [PostItem] = []
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        seedData()
        setupBindings()
        
        // Safety Timer (Simulated loop)
        Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
            self.checkForExpiredPosts()
        }
    }
    
    func setupBindings() {
        LocationManager.shared.$userLocation
            .compactMap { $0 }
            .throttle(for: .seconds(10), scheduler: RunLoop.main, latest: true) // Optimize: update calc every 10s max
            .sink { [weak self] location in
                self?.recalculateDistances(userLocation: location)
            }
            .store(in: &cancellables)
    }
    
    func seedData() {
        self.posts = MockData.samplePosts
    }
    
    // MARK: - Auth
    func login(email: String, password: String) -> Bool {
        // Find user matching email & password
        if let user = MockData.users.first(where: { $0.email.lowercased() == email.lowercased() && $0.password == password }) {
            self.currentUser = user
            self.isAuthenticated = true
            self.authError = nil
            return true
        } else {
            self.authError = "Invalid email or password. Access Denied."
            return false
        }
    }
    
    func logout() {
        self.currentUser = nil
        self.isAuthenticated = false
    }
    
    // MARK: - Post Management
    func addPost(_ post: PostItem) {
        // Prepend to show latest first
        posts.insert(post, at: 0)
    }
    
    func acceptPost(postId: UUID) {
        guard let index = posts.firstIndex(where: { $0.id == postId }), 
              let currentUser = currentUser else { return }
        
        var post = posts[index]
        post.status = .accepted
        post.acceptedByUserId = currentUser.id
        post.acceptedByName = currentUser.name
        
        posts[index] = post // Update in array
    }
    
    func completePost(postId: UUID) {
        guard let index = posts.firstIndex(where: { $0.id == postId }) else { return }
        posts[index].status = .completed
        
        // Boost Reliability Logic
        if let acceptorId = posts[index].acceptedByUserId {
            updateReliabilityScore(userId: acceptorId, change: 5) // +5 for completion
        }
    }
    
    // MARK: - Trust & Safety Logic
    
    func checkForExpiredPosts() {
        let now = Date()
        for i in 0..<posts.count {
            if posts[i].status == .accepted, let expiry = posts[i].expiryDate {
                if now > expiry {
                    // EXPIRED!
                    posts[i].status = .open // Return to pool (or make a new status 'expired')
                    posts[i].isGhosted = true
                    posts[i].acceptedByUserId = nil
                    posts[i].acceptedByName = nil
                    
                    // Penalty
                    if let acceptorId = posts[i].acceptedByUserId {
                        updateReliabilityScore(userId: acceptorId, change: -10) // -10 for ghosting
                    }
                }
            }
        }
    }
    
    func updateReliabilityScore(userId: UUID, change: Int) {
        // In real app, this would be an API call
        if var user = currentUser, user.id == userId {
            user.reliabilityScore = max(0, min(100, user.reliabilityScore + change))
            self.currentUser = user
        }
    }
    
    func recalculateDistances(userLocation: CLLocation) {
        for i in 0..<posts.count {
            let postLoc = CLLocation(latitude: posts[i].location.latitude, longitude: posts[i].location.longitude)
            let distanceInMeters = userLocation.distance(from: postLoc)
            posts[i].distance = distanceInMeters / 1000.0 // Convert to KM
        }
    }
    
    // MARK: - Getters for Feeds
    
    // Public Feed (Only Open items)
    var openPosts: [PostItem] {
        posts.filter { $0.status == .open }
    }
    
    // My Dashboard
    var myRequests: [PostItem] {
        guard let uid = currentUser?.id else { return [] }
        return posts.filter { $0.requesterId == uid }
    }
    
    var myAcceptedTasks: [PostItem] {
        guard let uid = currentUser?.id else { return [] }
        return posts.filter { $0.acceptedByUserId == uid }
    }
    
    // Helpers (Legacy support, filtered by Open)
    var needs: [PostItem] {
        posts.filter { $0.type == .need && $0.status == .open }
    }
    
    var donations: [PostItem] {
        posts.filter { $0.type == .donation && $0.status == .open }
    }
}
