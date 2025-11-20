import Foundation
import SwiftUI

struct Document: Identifiable, Codable {
    var id: UUID
    var vehicleId: UUID
    var type: DocumentType
    var title: String
    var documentData: Data?
    var photoData: Data?
    var issueDate: Date
    var expiryDate: Date?
    var reminderDays: Int?
    var notes: String?
    var createdAt: Date
    
    init(id: UUID = UUID(), vehicleId: UUID, type: DocumentType, title: String, documentData: Data? = nil, photoData: Data? = nil, issueDate: Date, expiryDate: Date? = nil, reminderDays: Int? = nil, notes: String? = nil, createdAt: Date = Date()) {
        self.id = id
        self.vehicleId = vehicleId
        self.type = type
        self.title = title
        self.documentData = documentData
        self.photoData = photoData
        self.issueDate = issueDate
        self.expiryDate = expiryDate
        self.reminderDays = reminderDays
        self.notes = notes
        self.createdAt = createdAt
    }
    
    var isExpired: Bool {
        guard let expiryDate = expiryDate else { return false }
        return Date() > expiryDate
    }
    
    var daysUntilExpiry: Int? {
        guard let expiryDate = expiryDate else { return nil }
        let calendar = Calendar.current
        return calendar.dateComponents([.day], from: Date(), to: expiryDate).day
    }
    
    var shouldShowReminder: Bool {
        guard let expiryDate = expiryDate, let reminderDays = reminderDays else { return false }
        let reminderDate = Calendar.current.date(byAdding: .day, value: -reminderDays, to: expiryDate) ?? expiryDate
        return Date() >= reminderDate
    }
}

enum DocumentType: String, CaseIterable, Codable {
    case insurance = "Insurance"
    case inspection = "Inspection"
    case registration = "Registration"
    case powerOfAttorney = "Power of Attorney"
    case purchaseContract = "Purchase Contract"
    case serviceBook = "Service Book"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .insurance: return "shield"
        case .inspection: return "checkmark.seal"
        case .registration: return "doc.text"
        case .powerOfAttorney: return "person.2"
        case .purchaseContract: return "doc.plaintext"
        case .serviceBook: return "book"
        case .other: return "doc"
        }
    }
    
    var color: Color {
        switch self {
        case .insurance: return .customBlue
        case .inspection: return .customGreen
        case .registration: return .customPurple
        case .powerOfAttorney: return .customOrange
        case .purchaseContract: return .customRed
        case .serviceBook: return .customBrown
        case .other: return .gray
        }
    }
} 