import SwiftUI
import PhotosUI

struct AddPartView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var partNumber = ""
    @State private var name = ""
    @State private var manufacturer = ""
    @State private var installationDate = Date()
    @State private var installationMileage = ""
    @State private var cost = ""
    @State private var notes = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    
    let vehicleId: UUID
    let onSave: (Part) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section("Part Photo") {
                    HStack {
                        Spacer()
                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            if let photoData = photoData,
                               let uiImage = UIImage(data: photoData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 100, height: 100)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            } else {
                                VStack {
                                    Image(systemName: "camera")
                                        .font(.title2)
                                        .foregroundColor(.blue)
                                    Text("Add Photo")
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                }
                                .frame(width: 100, height: 100)
                                .background(Color.white.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                        Spacer()
                    }
                }
                
                Section("Part Info") {
                    TextField("Part Number", text: $partNumber)
                    TextField("Name", text: $name)
                    TextField("Manufacturer", text: $manufacturer)
                }
                
                Section("Installation") {
                    DatePicker("Installation Date", selection: $installationDate, displayedComponents: .date)
                    
                    TextField("Mileage at installation (km)", text: $installationMileage)
                        .keyboardType(.numberPad)
                }
                
                Section("Cost") {
                    TextField("Cost ($)", text: $cost)
                        .keyboardType(.decimalPad)
                }
                
                Section("Notes") {
                    TextField("Additional notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
            }
            .navigationTitle("New Part")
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
                    Button(action: savePart) {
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
        !name.isEmpty && !manufacturer.isEmpty && !installationMileage.isEmpty && !cost.isEmpty
    }
    
    private func savePart() {
        print("Save tapped (AddPartView)")
        guard let mileageValue = Double(installationMileage),
              let costValue = Double(cost) else { print("Mileage or Cost invalid"); return }
        
        let part = Part(
            vehicleId: vehicleId,
            partNumber: partNumber.trimmingCharacters(in: .whitespacesAndNewlines),
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            manufacturer: manufacturer.trimmingCharacters(in: .whitespacesAndNewlines),
            installationDate: installationDate,
            installationMileage: mileageValue,
            cost: costValue,
            photoData: photoData,
            notes: notes.isEmpty ? nil : notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        print("Calling onSave (AddPartView)")
        onSave(part)
        dismiss()
    }
}

struct PartRowView: View {
    let part: Part
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                // Part photo or placeholder
                if let photoData = part.photoData,
                   let uiImage = UIImage(data: photoData) {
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
                            Image(systemName: "gearshape")
                                .foregroundColor(.white.opacity(0.7))
                        )
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(part.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(part.manufacturer)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                    
                    if !part.partNumber.isEmpty {
                        Text("№ \(part.partNumber)")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(part.cost, specifier: "%.0f") $")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                    
                    Text("\(Int(part.installationMileage)) km")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            
            HStack {
                Text(part.installationDate, style: .date)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                
                Spacer()
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
            
            if let notes = part.notes, !notes.isEmpty {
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
    AddPartView(vehicleId: UUID()) { _ in }
} 