import SwiftUI
import UniformTypeIdentifiers

@main
struct CinoEXEApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ExecutableItem: Identifiable {
    let id = UUID()
    let url: URL
    var name: String { url.lastPathComponent }
}

struct ContentView: View {
    @State private var files: [ExecutableItem] = []
    @State private var showingImporter = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "desktopcomputer")
                    .font(.system(size: 54, weight: .light))
                    .foregroundStyle(.blue)
                Text("CinoEXE").font(.largeTitle.bold())
                Text("Windows compatibility for iPad").foregroundStyle(.secondary)
                Button { showingImporter = true } label: {
                    Label("Import .exe files", systemImage: "plus.circle.fill")
                        .font(.headline).frame(maxWidth: .infinity).padding()
                        .background(.blue, in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.white)
                }.padding(.horizontal)
                if files.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "shippingbox")
                            .font(.system(size: 38))
                            .foregroundStyle(.secondary)
                        Text("No programs imported")
                            .font(.headline)
                        Text("Choose a Windows .exe file to add it to your local library.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
                } else {
                    List {
                        Section("Your programs") {
                            ForEach(files) { item in Label(item.name, systemImage: "app") }
                        }
                    }.listStyle(.insetGrouped)
                }
                Text("Import and library are available. Windows execution is not implemented in this build.")
                    .font(.footnote).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center).padding(.horizontal)
            }
            .padding(.top, 24)
            .navigationTitle("Library")
            .navigationBarTitleDisplayMode(.inline)
            .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.data], allowsMultipleSelection: true) { result in
                guard case .success(let urls) = result else { return }
                for url in urls where url.pathExtension.lowercased() == "exe" {
                    files.append(ExecutableItem(url: url))
                }
            }
        }
    }
}
