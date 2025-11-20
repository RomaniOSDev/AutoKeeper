import SwiftUI
import PhotosUI

struct AddDocumentView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var type = DocumentType.insurance
    @State private var title = ""
    @State private var issueDate = Date()
    @State private var expiryDate: Date?
    @State private var reminderDays = 30
    @State private var notes = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var hasExpiryDate = false
    
    let vehicleId: UUID
    let onSave: (Document) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section("Document Photo") {
                    HStack {
                        Spacer()
                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            if let photoData = photoData,
                               let uiImage = UIImage(data: photoData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 120, height: 120)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            } else {
                                VStack {
                                    Image(systemName: "doc.text")
                                        .font(.largeTitle)
                                        .foregroundColor(.blue)
                                    Text("Add Photo")
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                }
                                .frame(width: 120, height: 120)
                                .background(Color.white.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                        Spacer()
                    }
                }
                
                Section("Document Type") {
                    Picker("Type", selection: $type) {
                        ForEach(DocumentType.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.rawValue)
                            }
                            .tag(type)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                Section("Info") {
                    TextField("Document Title", text: $title)
                    
                    DatePicker("Issue Date", selection: $issueDate, displayedComponents: .date)
                }
                
                Section("Expiration") {
                    Toggle("Has Expiry Date", isOn: $hasExpiryDate)
                    
                    if hasExpiryDate {
                        DatePicker("Expiry Date", selection: Binding(
                            get: { expiryDate ?? Date() },
                            set: { expiryDate = $0 }
                        ), displayedComponents: .date)
                        
                        HStack {
                            Text("Remind before")
                            Spacer()
                            Picker("Days", selection: $reminderDays) {
                                Text("7 days").tag(7)
                                Text("14 days").tag(14)
                                Text("30 days").tag(30)
                                Text("60 days").tag(60)
                            }
                            .pickerStyle(MenuPickerStyle())
                        }
                    }
                }
                
                Section("Notes") {
                    TextField("Additional notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
            }
            .navigationTitle("New Document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
            }
            .safeAreaInset(edge: .bottom) {
                HStack(spacing: 20) {
                    Button(action: { dismiss() }) {
                        HStack(spacing: 8) {
                            Image(systemName: "xmark.circle.fill").font(.title2)
                            Text("Cancel")
                                .font(.headline)
                                .fontWeight(.bold)
                                .shadow(color: .black.opacity(0.5), radius: 1, x: 0, y: 1)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color(red:0.7,green:0,blue:0), Color.orange]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: .black.opacity(0.25), radius: 8, x: 0, y: 4)
                        )
                    }
                    Button(action: saveDocument) {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill").font(.title2)
                            Text("Save")
                                .font(.headline)
                                .fontWeight(.bold)
                                .shadow(color: .black.opacity(0.5), radius: 1, x: 0, y: 1)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(
                                    isFormValid ?
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color(red:0,green:0.2,blue:0.7), Color(red:0,green:0.5,blue:1)]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ) :
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color(red:0.2,green:0.2,blue:0.2), Color(red:0.1,green:0.1,blue:0.1)]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: isFormValid ? .black.opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
                        )
                    }
                    .disabled(!isFormValid)
                }
                .padding(.vertical, 16)
                .background(Color.clear)
            }
        }
        .onChange(of: selectedPhoto) { newValue in
            Task {
                if let newValue = newValue {
                    if let data = try? await newValue.loadTransferable(type: Data.self) {
                        await MainActor.run {
                            photoData = data
                        }
                    }
                }
            }
        }
    }
    
    private var isFormValid: Bool {
        !title.isEmpty
    }
    
    private func saveDocument() {
        print("Save tapped (AddDocumentView)")
        let document = Document(
            vehicleId: vehicleId,
            type: type,
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            photoData: photoData,
            issueDate: issueDate,
            expiryDate: hasExpiryDate ? expiryDate : nil,
            reminderDays: hasExpiryDate ? reminderDays : nil,
            notes: notes.isEmpty ? nil : notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        print("Calling onSave (AddDocumentView)")
        onSave(document)
        dismiss()
    }
}

struct DocumentRowView: View {
    let document: Document
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                // Document photo or placeholder
                if let documentData = document.documentData,
                   let uiImage = UIImage(data: documentData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 50, height: 50)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white.opacity(0.1))
                        .frame(width: 50, height: 50)
                        .overlay(
                            Image(systemName: document.type.icon)
                                .foregroundColor(document.type.color)
                        )
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(document.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(document.type.rawValue)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("Issued: \(document.issueDate, style: .date)")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    if let expiryDate = document.expiryDate {
                        if document.isExpired {
                            Text("Expired")
                                .font(.caption)
                                .foregroundColor(.red)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(4)
                        } else if let daysUntil = document.daysUntilExpiry {
                            Text("\(daysUntil) days")
                                .font(.caption)
                                .foregroundColor(daysUntil <= 30 ? .orange : .white.opacity(0.7))
                        }
                        
                        Text(expiryDate, style: .date)
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
            
            HStack {
                if document.shouldShowReminder {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                        .font(.caption)
                }
                
                Spacer()
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
            
            if let notes = document.notes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.top, 4)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    AddDocumentView(vehicleId: UUID()) { _ in }
} 