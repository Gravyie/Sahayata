import Foundation
import UIKit

struct TaxCertificate: Identifiable, Codable, Sendable {
    var id: UUID = UUID()
    var certificateNumber: String
    var donorName: String
    var donorPAN: String
    var receiverName: String
    var receiver80GNumber: String
    var date: Date
    var donationType: String
    var estimatedValue: Double
    var location: String
    
    // Storing image as Data for Codable conformance
    var proofImageData: Data?
    
    // Helper to get UIImage
    var proofImage: UIImage? {
        guard let data = proofImageData else { return nil }
        return UIImage(data: data)
    }
    
    // Custom formatted date getter
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
    
    // Formatted currency getter
    var formattedValue: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "en_IN") // Indian Rupee
        return formatter.string(from: NSNumber(value: estimatedValue)) ?? "₹\(estimatedValue)"
    }
}
