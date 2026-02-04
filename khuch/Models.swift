import Foundation
import SwiftUI
import CoreLocation

// MARK: - Enums
enum PostType: String, Codable, CaseIterable {
    case need = "Need"
    case donation = "Donation"
}

enum NeedCategory: String, Codable, CaseIterable {
    case food = "Food"
    case medicines = "Medicines"
    case books = "Books"
    case clothes = "Clothes"
    case blood = "Blood"
    case emergency = "Emergency"
    
    var icon: String {
        switch self {
        case .food: return "fork.knife.circle.fill"
        case .medicines: return "pills.circle.fill"
        case .books: return "book.circle.fill"
        case .clothes: return "tshirt.fill"
        case .blood: return "drop.fill"
        case .emergency: return "exclamationmark.triangle.fill"
        }
    }
}

enum UrgencyLevel: String, Codable, CaseIterable {
    case low = "Low"
    case moderate = "Moderate"
    case critical = "Critical"
    
    var color: Color {
        switch self {
        case .low: return .green
        case .moderate: return .orange
        case .critical: return .red
        }
    }
}

enum PostStatus: String, Codable, CaseIterable {
    case open = "Open"
    case accepted = "Accepted"
    case completed = "Completed"
    
    var color: Color {
        switch self {
        case .open: return .green
        case .accepted: return .orange
        case .completed: return .gray
        }
    }
}

struct LocationCoordinate: Codable, Equatable {
    var latitude: Double
    var longitude: Double
    
    // Helper for MapKit
    var clLocationCoordinate2D: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

// MARK: - User Model
enum VerificationStatus: String, Codable {
    case unverified = "Unverified"
    case pending = "Pending"
    case verified = "Verified"
    
    var icon: String {
        switch self {
        case .verified: return "checkmark.seal.fill"
        case .pending: return "clock.fill"
        case .unverified: return "exclamationmark.triangle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .verified: return .blue
        case .pending: return .orange
        case .unverified: return .gray
        }
    }
}

struct User: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var email: String
    var password: String
    var role: String // "Donor", "Volunteer", "NGO"
    var bio: String
    var profileImage: String
    
    // Impact Stats
    var livesImpacted: Int
    var donationsVerified: Int
    var volunteerHours: Int
    
    // Trust & Safety
    var verificationStatus: VerificationStatus = .unverified
    var darpanId: String? = nil
    var reliabilityScore: Int = 100 // Default score
}

// MARK: - Post Item Model
struct PostItem: Identifiable, Codable {
    var id: UUID = UUID()
    var type: PostType
    var title: String
    var description: String
    var category: NeedCategory
    var urgency: UrgencyLevel
    var location: LocationCoordinate
    var distance: Double
    
    // Requester Info
    var requesterId: UUID
    var requesterName: String
    
    // Status Logic
    var status: PostStatus = .open
    var acceptedByUserId: UUID? = nil // Who accepted it
    var acceptedByName: String? = nil // Name of acceptor
    
    var timestamp: Date
    // Expiry & Ghosting Logic
    var expiryDate: Date? = nil
    var isGhosted: Bool = false
    
    // Handshake
    var qrCodeString: String? = nil
    
    // Donation Specifics
    var condition: String? = nil
    
    var imageUrl: String? = nil
}

// MARK: - Mock Data
struct MockData {
    // Default User ID for consistency
    static let defaultUserId = UUID()
    
    static let users: [User] = [
        User(id: defaultUserId, name: "Aarav Sharma", email: "aarav@test.com", password: "password", role: "Donor", bio: "Techie & Volunteer", profileImage: "person.circle", livesImpacted: 125, donationsVerified: 15, volunteerHours: 45, verificationStatus: .verified, reliabilityScore: 98),
        User(name: "Priya Singh", email: "priya@test.com", password: "password", role: "Volunteer", bio: "Social Worker", profileImage: "person.circle.fill", livesImpacted: 350, donationsVerified: 50, volunteerHours: 200, verificationStatus: .verified, reliabilityScore: 100)
    ]
    
    static let samplePosts: [PostItem] = [
        // Community Posts (Open)
        PostItem(type: .need, title: "Food for 50 people", description: "Need cooked meals for labor camp near CP.", category: .food, urgency: .critical, location: LocationCoordinate(latitude: 28.6139, longitude: 77.2090), distance: 0.5, requesterId: UUID(), requesterName: "Shelter Home", timestamp: Date(), qrCodeString: UUID().uuidString, imageUrl: "photo1"),
        
        PostItem(type: .need, title: "O Positive Blood", description: "Urgent requirement at City Hospital.", category: .blood, urgency: .critical, location: LocationCoordinate(latitude: 28.6300, longitude: 77.2200), distance: 2.5, requesterId: UUID(), requesterName: "City Hospital", timestamp: Date(), qrCodeString: UUID().uuidString, imageUrl: "photo2"),
        
        // My Requests (Posted by User)
        PostItem(type: .donation, title: "Math Textbooks", description: "Class 10-12 NCERT books in good condition.", category: .books, urgency: .low, location: LocationCoordinate(latitude: 28.6200, longitude: 77.2100), distance: 0.0, requesterId: defaultUserId, requesterName: "Aarav Sharma", timestamp: Date().addingTimeInterval(-86400), qrCodeString: UUID().uuidString, condition: "Used - Good", imageUrl: "photo3"),
        
        PostItem(type: .need, title: "Blankets for Night Shelter", description: "Urgent need for 10 blankets due to cold wave.", category: .clothes, urgency: .moderate, location: LocationCoordinate(latitude: 28.6200, longitude: 77.2100), distance: 0.0, requesterId: defaultUserId, requesterName: "Aarav Sharma", status: .accepted, acceptedByUserId: UUID(), acceptedByName: "Priya Singh", timestamp: Date().addingTimeInterval(-172800), expiryDate: Date().addingTimeInterval(3600), qrCodeString: UUID().uuidString, imageUrl: "photo4"),
        
        // My Impact (Accepted by User)
        PostItem(type: .need, title: "Medicines for Senior Citizen", description: "Prescription medicines delivery needed.", category: .medicines, urgency: .critical, location: LocationCoordinate(latitude: 28.6400, longitude: 77.2300), distance: 3.2, requesterId: UUID(), requesterName: "Old Age Home", status: .accepted, acceptedByUserId: defaultUserId, acceptedByName: "Aarav Sharma", timestamp: Date().addingTimeInterval(-43200), expiryDate: Date().addingTimeInterval(7200), qrCodeString: UUID().uuidString, imageUrl: "photo5"),
        
        PostItem(type: .donation, title: "Rice Bags Pickup", description: "Pickup 2 bags of rice from donor.", category: .food, urgency: .low, location: LocationCoordinate(latitude: 28.6500, longitude: 77.2400), distance: 4.0, requesterId: UUID(), requesterName: "Local NGO", status: .completed, acceptedByUserId: defaultUserId, acceptedByName: "Aarav Sharma", timestamp: Date().addingTimeInterval(-259200), qrCodeString: UUID().uuidString, imageUrl: "photo6")
    ]
}
