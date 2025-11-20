import SwiftUI
import PhotosUI

struct AddVehicleView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedBrand = brands[0]
    @State private var customBrand = ""
    @State private var model = ""
    @State private var manufactureYear: Int = Calendar.current.component(.year, from: Date())
    @State private var vin = ""
    @State private var mileage = ""
    @State private var fuelType = FuelType.gasoline
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var showingImagePicker = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    @State private var showValidation = false
    @State private var modelError = false
    @State private var vinError = false
    @State private var mileageError = false
    @State private var customBrandError = false
    
    let onSave: (Vehicle) -> Void
    
    static let brands: [String] = [
        "Toyota", "BMW", "Mercedes-Benz", "Audi", "Volkswagen", "Ford", "Honda", "Hyundai", "Kia", "Nissan", "Lexus", "Mazda", "Skoda", "Volvo", "Land Rover", "Jeep", "Tesla", "Porsche", "Mitsubishi", "Peugeot", "Renault", "Suzuki", "Subaru", "Infiniti", "Genesis", "Mini", "Fiat", "Citroen", "Opel", "Chevrolet", "Cadillac", "Chrysler", "Dodge", "Jaguar", "Alfa Romeo", "Acura", "Seat", "SsangYong", "BYD", "Chery", "Geely", "Haval", "GAC", "Great Wall", "Lada", "UAZ", "GAZ", "ZAZ", "Moskvich", "Other"
    ]

    var body: some View {
        ZStack {
            // Modern gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.2),
                    Color(red: 0.05, green: 0.05, blue: 0.1),
                    Color(red: 0.02, green: 0.02, blue: 0.05)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Animated background elements
            GeometryReader { geometry in
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue.opacity(0.2), Color.cyan.opacity(0.1)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 200, height: 200)
                        .offset(x: geometry.size.width * 0.8, y: geometry.size.height * 0.1)
                        .blur(radius: 60)
                    
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.green.opacity(0.15), Color.mint.opacity(0.1)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 150, height: 150)
                        .offset(x: geometry.size.width * 0.1, y: geometry.size.height * 0.8)
                        .blur(radius: 40)
                }
            }
            
            ScrollView {
                VStack(spacing: 24) {
                    // Photo picker section
                    modernPhotoPicker
                    
                    // Main info section
                    ModernFormSection(
                        title: "Main Information",
                        icon: "car.fill",
                        gradient: [Color.blue, Color.cyan]
                    ) {
                        VStack(spacing: 16) {
                            ModernPickerField(
                                title: "Brand",
                                selection: $selectedBrand,
                                options: Self.brands,
                                icon: "car.fill"
                            )
                            
                            if selectedBrand == "Other" {
                                ModernTextField(
                                    title: "Custom Brand",
                                    text: $customBrand,
                                    placeholder: "Enter brand name",
                                    icon: "pencil",
                                    isRequired: true,
                                    highlightError: showValidation && customBrandError
                                )
                            }
                            
                            ModernTextField(
                                title: "Model",
                                text: $model,
                                placeholder: "Enter model",
                                icon: "car",
                                isRequired: true,
                                highlightError: showValidation && modelError
                            )
                            
                            ModernPickerField(
                                title: "Year",
                                selection: $manufactureYear,
                                options: Array(2010...Calendar.current.component(.year, from: Date())),
                                icon: "calendar"
                            )
                            
                            ModernTextField(
                                title: "VIN",
                                text: $vin,
                                placeholder: "Enter VIN",
                                icon: "number",
                                autocapitalization: .characters,
                                isRequired: true,
                                highlightError: showValidation && vinError
                            )
                        }
                    }
                    
                    // Technical details section
                    ModernFormSection(
                        title: "Technical Details",
                        icon: "gearshape.fill",
                        gradient: [Color.green, Color.mint]
                    ) {
                        VStack(spacing: 16) {
                            ModernTextField(
                                title: "Mileage",
                                text: $mileage,
                                placeholder: "Enter mileage (km)",
                                icon: "speedometer",
                                keyboardType: .numberPad,
                                isRequired: true,
                                highlightError: showValidation && mileageError
                            )
                            
                            ModernPickerField(
                                title: "Fuel Type",
                                selection: $fuelType,
                                options: FuelType.allCases,
                                icon: "fuelpump.fill"
                            ) { fuelType in
                                AnyView(
                                    HStack {
                                        Image(systemName: fuelType.icon)
                                            .foregroundStyle(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [.cyan, .blue]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                        Text(fuelType.rawValue)
                                            .foregroundColor(.white)
                                    }
                                )
                            }
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("New Vehicle")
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
                Button(action: saveVehicle) {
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
        .alert("Error", isPresented: $showingErrorAlert) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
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
    
    private var modernPhotoPicker: some View {
        VStack(spacing: 16) {
            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                if let photoData = photoData, let uiImage = UIImage(data: photoData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 140, height: 140)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.white.opacity(0.4), .clear]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 2
                                )
                        )
                        .shadow(color: .black.opacity(0.3), radius: 12, x: 0, y: 6)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.blue.opacity(0.3), Color.cyan.opacity(0.2)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 140, height: 140)
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(
                                        LinearGradient(
                                            gradient: Gradient(colors: [.white.opacity(0.3), .clear]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1
                                    )
                            )
                        
                        VStack(spacing: 8) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 40, weight: .light))
                                .foregroundStyle(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.white, .gray]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            
                            Text("Add Photo")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundStyle(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.white, .gray]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                    }
                    .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                }
            }
        }
        .padding(.top, 20)
    }
    
    private var isFormValid: Bool {
        let brandValid = selectedBrand == "Other" ? !customBrand.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty : true
        let modelValid = !model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let mileageValid = !mileage.isEmpty && Double(mileage) != nil
        
        if showValidation {
            print("DEBUG: Form validation - Brand: \(brandValid), Model: \(modelValid), Mileage: \(mileageValid)")
            print("DEBUG: Brand: '\(selectedBrand)', CustomBrand: '\(customBrand)', Model: '\(model)', Mileage: '\(mileage)'")
        }
        
        return brandValid && modelValid && mileageValid
    }
    
    private func validateFields() {
        modelError = model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        vinError = vin.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        mileageError = mileage.isEmpty || Double(mileage) == nil
        customBrandError = selectedBrand == "Other" && customBrand.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        
        print("DEBUG: Validation results - Model: \(modelError), VIN: \(vinError), Mileage: \(mileageError), CustomBrand: \(customBrandError)")
    }
    
    private func saveVehicle() {
        print("DEBUG: Save button tapped")
        
        // Validate all fields
        validateFields()
        
        // Show validation errors
        showValidation = true
        
        // Check if any errors exist
        if modelError || vinError || mileageError || customBrandError {
            print("DEBUG: Validation errors found - Model: \(modelError), VIN: \(vinError), Mileage: \(mileageError), CustomBrand: \(customBrandError)")
            return
        }
        
        // If we get here, all validation passed
        guard let mileageValue = Double(mileage) else { 
            print("ERROR: Failed to convert mileage '\(mileage)' to Double")
            return 
        }
        
        let brandToSave = selectedBrand == "Other" ? customBrand.trimmingCharacters(in: .whitespacesAndNewlines) : selectedBrand
        let modelToSave = model.trimmingCharacters(in: .whitespacesAndNewlines)
        let vinToSave = vin.trimmingCharacters(in: .whitespacesAndNewlines)
        
        print("DEBUG: Saving vehicle with:")
        print("  - Brand: '\(brandToSave)'")
        print("  - Model: '\(modelToSave)'")
        print("  - Year: \(manufactureYear)")
        print("  - VIN: '\(vinToSave)'")
        print("  - Mileage: \(mileageValue)")
        print("  - Fuel Type: \(fuelType.rawValue)")
        print("  - Photo Data: \(photoData != nil ? "Present" : "None")")
        
        let vehicle = Vehicle(
            brand: brandToSave,
            model: modelToSave,
            year: manufactureYear,
            vin: vinToSave,
            mileage: mileageValue,
            fuelType: fuelType,
            photoData: photoData
        )
        
        print("DEBUG: Vehicle created successfully with ID: \(vehicle.id)")
        print("DEBUG: Calling onSave callback")
        
        onSave(vehicle)
        print("DEBUG: onSave callback completed")
        dismiss()
        print("DEBUG: View dismissed")
    }
}

struct ModernFormSection<Content: View>: View {
    let title: String
    let icon: String
    let gradient: [Color]
    let content: Content
    
    init(title: String, icon: String, gradient: [Color], @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.gradient = gradient
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Section header
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: gradient),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: [.white, .gray]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            // Section content
            VStack(spacing: 16) {
                content
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [.white.opacity(0.2), .clear]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
    }
}

struct ModernTextField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    let icon: String
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences
    var isRequired: Bool = false
    var highlightError: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.subheadline)
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: [.cyan, .blue]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white.opacity(0.8))
                if isRequired {
                    Text("*")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                }
            }
            
            if highlightError {
                Text("DEBUG: Field '\(title)' has error highlight")
                    .font(.caption2)
                    .foregroundColor(.red)
            }
            
            TextField(placeholder, text: $text)
                .textFieldStyle(PlainTextFieldStyle())
                .font(.body)
                .foregroundColor(.white)
                .keyboardType(keyboardType)
                .textInputAutocapitalization(autocapitalization)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(
                                    highlightError ? Color.red : Color.white.opacity(0.3),
                                    lineWidth: highlightError ? 2 : 1
                                )
                        )
                )
        }
    }
}

struct ModernPickerField<T: Hashable>: View {
    let title: String
    @Binding var selection: T
    let options: [T]
    let icon: String
    var customRow: ((T) -> AnyView)? = nil
    
    init(title: String, selection: Binding<T>, options: [T], icon: String, @ViewBuilder customRow: @escaping (T) -> AnyView) {
        self.title = title
        self._selection = selection
        self.options = options
        self.icon = icon
        self.customRow = customRow
    }
    
    init(title: String, selection: Binding<T>, options: [T], icon: String) {
        self.title = title
        self._selection = selection
        self.options = options
        self.icon = icon
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.subheadline)
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: [.cyan, .blue]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white.opacity(0.8))
            }
            
            Menu {
                ForEach(options, id: \.self) { option in
                    Button(action: { selection = option }) {
                        if let customRow = customRow {
                            customRow(option)
                        } else {
                            Text("\(option)")
                                .foregroundColor(.white)
                        }
                    }
                }
            } label: {
                HStack {
                    if let customRow = customRow {
                        customRow(selection)
                    } else {
                        Text("\(selection)")
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.white.opacity(0.3), .clear]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                )
            }
        }
    }
}

struct ModernSaveButton: View {
    let action: () -> Void
    let isEnabled: Bool
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.headline)
                Text("Save")
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        isEnabled ?
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue, Color.cyan]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) :
                        LinearGradient(
                            gradient: Gradient(colors: [Color.gray, Color.gray.opacity(0.7)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: isEnabled ? .black.opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
            )
        }
        .disabled(!isEnabled)
    }
}

#Preview {
    AddVehicleView { _ in }
} 