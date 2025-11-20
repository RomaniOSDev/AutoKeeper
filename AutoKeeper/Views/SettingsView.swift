import SwiftUI
import UniformTypeIdentifiers
import StoreKit

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dataManager = DataManager.shared
    @State private var showingResetAlert = false
    @State private var showingExportSheet = false
    @State private var showingImportPicker = false
    @State private var showingSuccessAlert = false
    @State private var alertMessage = ""
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = true
    
    var body: some View {
        NavigationView {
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
                                    gradient: Gradient(colors: [Color.purple.opacity(0.2), Color.pink.opacity(0.1)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 180, height: 180)
                            .offset(x: geometry.size.width * 0.8, y: geometry.size.height * 0.1)
                            .blur(radius: 50)
                        
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.cyan.opacity(0.15), Color.blue.opacity(0.1)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 120, height: 120)
                            .offset(x: geometry.size.width * 0.1, y: geometry.size.height * 0.8)
                            .blur(radius: 35)
                    }
                }
                
                VStack(spacing: 0) {
                    HStack {
                        Text("Settings")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.white, Color.gray.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .black.opacity(0.4), radius: 2, x: 0, y: 1)
                        Spacer()
                        Button("Done") {
                            dismiss()
                        }
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(
                            LinearGradient(
                                gradient: Gradient(colors: [.white, .gray]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    }
                    .padding([.horizontal, .top])
                    
                    ScrollView {
                        VStack(spacing: 24) {
                            ModernSettingsSection(
                                title: "About",
                                icon: "info.circle.fill",
                                gradient: [Color.orange, Color.yellow]
                            ) {
                                VStack(spacing: 16) {
                                    ModernSettingsRow(
                                        title: "Version",
                                        value: "1.0.0",
                                        icon: "app.badge.fill",
                                        color: .blue
                                    )
                                    
                                    ModernSettingsButton(
                                        title: "Privacy Policy",
                                        icon: "hand.raised.fill",
                                        gradient: [Color.blue, Color.cyan],
                                        action: openPrivacyPolicy
                                    )
                                    
                                    ModernSettingsButton(
                                        title: "Rate App",
                                        icon: "star.fill",
                                        gradient: [Color.yellow, Color.orange],
                                        action: rateApp
                                    )
                                    
                                    ModernSettingsButton(
                                        title: "Reset Data",
                                        icon: "trash.fill",
                                        gradient: [Color.red, Color.orange],
                                        action: { showingResetAlert = true }
                                    )
                                    
                                    ModernSettingsButton(
                                        title: "Show Onboarding",
                                        icon: "book.fill",
                                        gradient: [Color.purple, Color.pink],
                                        action: { hasSeenOnboarding = false }
                                    )
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .alert("Reset Data", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                dataManager.resetAllData()
                alertMessage = "All data has been deleted"
                showingSuccessAlert = true
            }
        } message: {
            Text("This will delete all cars, maintenance, fuel, parts, and documents. This cannot be undone.")
        }
        .alert("Success", isPresented: $showingSuccessAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
        .fileExporter(
            isPresented: $showingExportSheet,
            document: GarageDataDocument(data: dataManager.exportData() ?? Data()),
            contentType: .json,
            defaultFilename: "MyGarage_Backup_\(Date().formatted(date: .abbreviated, time: .omitted)).json"
        ) { result in
            switch result {
            case .success:
                alertMessage = "Data exported successfully"
                showingSuccessAlert = true
            case .failure:
                alertMessage = "Export failed"
                showingSuccessAlert = true
            }
        }
        .fileImporter(
            isPresented: $showingImportPicker,
            allowedContentTypes: [.json],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                do {
                    let data = try Data(contentsOf: url)
                    if dataManager.importData(data) {
                        alertMessage = "Data imported successfully"
                    } else {
                        alertMessage = "Import failed"
                    }
                    showingSuccessAlert = true
                } catch {
                    alertMessage = "File read error"
                    showingSuccessAlert = true
                }
            case .failure:
                alertMessage = "File selection error"
                showingSuccessAlert = true
            }
        }
    }
    
    private func openPrivacyPolicy() {
        if let url = URL(string: "https://www.termsfeed.com/live/f68f39b5-a577-4a12-acde-aa6aca549a28") {
            UIApplication.shared.open(url)
        }
    }
    
    private func rateApp() {
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: scene)
        }
    }
}

struct ModernSettingsSection<Content: View>: View {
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
            VStack(spacing: 12) {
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

struct ModernSettingsButton: View {
    let title: String
    let icon: String
    let gradient: [Color]
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: gradient),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Text(title)
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.25), radius: 1, x: 0, y: 1)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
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
        .buttonStyle(PlainButtonStyle())
    }
}

struct ModernStatRow: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [color, color.opacity(0.7)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text(title)
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(Color.white.opacity(0.92))
                .shadow(color: .black.opacity(0.18), radius: 1, x: 0, y: 1)
            
            Spacer()
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.22), radius: 1, x: 0, y: 1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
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

struct ModernSettingsRow: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [color, color.opacity(0.7)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text(title)
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(Color.white.opacity(0.92))
                .shadow(color: .black.opacity(0.18), radius: 1, x: 0, y: 1)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.22), radius: 1, x: 0, y: 1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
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

struct GarageDataDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    
    let data: Data
    
    init(data: Data) {
        self.data = data
    }
    
    init(configuration: ReadConfiguration) throws {
        data = Data()
    }
    
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

#Preview {
    SettingsView()
} 
