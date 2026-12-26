import SwiftUI
import UniformTypeIdentifiers

@main
struct CinoEXEApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ExecutableItem: Identifiable {
    let url: URL
    var id: String { url.lastPathComponent }
    var name: String { url.lastPathComponent }
    var size: String {
        let bytes = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(bytes))
    }
}

struct ContentView: View {
    @State private var files: [ExecutableItem] = []
    @State private var showingImporter = false
    @State private var importError: String?
    @State private var showingError = false

    private var programsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Programs", isDirectory: true)
    }

    var body: some View {
        GeometryReader { geometry in
            let wide = geometry.size.width >= 900
            let columns = Array(repeating: GridItem(.flexible(), spacing: 18), count: wide ? 3 : (geometry.size.width >= 600 ? 2 : 1))

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    header(wide: wide)

                    Button {
                        showingImporter = true
                    } label: {
                        Label("Import Windows program", systemImage: "plus")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 16)
                            .frame(maxWidth: wide ? 340 : .infinity)
                            .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(.plain)

                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Your library")
                                .font(.title2.bold())
                            Spacer()
                            Text("\(files.count) PROGRAMS")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }

                        if files.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "shippingbox")
                                    .font(.system(size: 42, weight: .light))
                                    .foregroundStyle(.secondary)
                                Text("Your library is empty")
                                    .font(.system(.title3, weight: .semibold))
                                Text("Import a Windows .exe file. It will be copied into CinoEXE and stay available in your library.")
                                    .font(.body)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: 440)
                            }
                            .frame(maxWidth: .infinity, minHeight: 230)
                            .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 22))
                        } else {
                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(files) { file in
                                    HStack(spacing: 14) {
                                        Image(systemName: "app.dashed")
                                            .font(.system(size: 28))
                                            .foregroundStyle(Color.accentColor)
                                            .frame(width: 54, height: 54)
                                            .background(Color.accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
                                        VStack(alignment: .leading, spacing: 5) {
                                            Text(file.name)
                                                .font(.headline)
                                                .lineLimit(1)
                                            Text(file.size)
                                                .font(.subheadline)
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer(minLength: 0)
                                    }
                                    .padding(16)
                                    .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18))
                                }
                            }
                        }
                    }

                    Text("CinoEXE can import and store .exe files. Running Windows programs is not available yet.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, wide ? 40 : 22)
                .padding(.vertical, 30)
                .frame(maxWidth: 1120)
                .frame(maxWidth: .infinity)
            }
            .background(Color(uiColor: .systemBackground))
        }
        .fileImporter(
            isPresented: $showingImporter,
            allowedContentTypes: [.item],
            allowsMultipleSelection: true
        ) { result in
            switch result {
            case .success(let urls):
                importFiles(urls)
            case .failure(let error):
                importError = error.localizedDescription
                showingError = true
            }
        }
        .alert("Import failed", isPresented: $showingError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(importError ?? "The selected file could not be imported.")
        }
        .onAppear(perform: loadLibrary)
    }

    @ViewBuilder
    private func header(wide: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: "desktopcomputer")
                    .font(.system(size: 34, weight: .medium))
                    .foregroundStyle(Color.accentColor)
                Text("CinoEXE")
                    .font(.system(size: wide ? 42 : 34, weight: .bold, design: .rounded))
            }
            Text("Your Windows program library")
                .font(.title3)
                .foregroundStyle(.secondary)
        }
    }

    private func loadLibrary() {
        do {
            try FileManager.default.createDirectory(at: programsDirectory, withIntermediateDirectories: true)
            let urls = try FileManager.default.contentsOfDirectory(
                at: programsDirectory,
                includingPropertiesForKeys: [.fileSizeKey],
                options: [.skipsHiddenFiles]
            )
            files = urls.filter { $0.pathExtension.lowercased() == "exe" }
                .map { ExecutableItem(url: $0) }
                .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        } catch {
            importError = error.localizedDescription
            showingError = true
        }
    }

    private func importFiles(_ urls: [URL]) {
        do {
            try FileManager.default.createDirectory(at: programsDirectory, withIntermediateDirectories: true)
            for source in urls where source.pathExtension.lowercased() == "exe" {
                let hasAccess = source.startAccessingSecurityScopedResource()
                defer {
                    if hasAccess { source.stopAccessingSecurityScopedResource() }
                }

                let destination = uniqueDestination(for: source.lastPathComponent)
                let coordinator = NSFileCoordinator()
                var coordinationError: NSError?
                coordinator.coordinate(readingItemAt: source, options: [], error: &coordinationError) { readableURL in
                    do {
                        try FileManager.default.copyItem(at: readableURL, to: destination)
                    } catch {
                        importError = error.localizedDescription
                    }
                }
                if let coordinationError {
                    throw coordinationError
                }
                if let importError {
                    throw NSError(domain: "CinoEXE.Import", code: 1, userInfo: [NSLocalizedDescriptionKey: importError])
                }
            }
            loadLibrary()
        } catch {
            importError = error.localizedDescription
            showingError = true
        }
    }

    private func uniqueDestination(for filename: String) -> URL {
        let base = URL(fileURLWithPath: filename).deletingPathExtension().lastPathComponent
        let ext = URL(fileURLWithPath: filename).pathExtension
        var candidate = programsDirectory.appendingPathComponent(filename)
        var number = 2
        while FileManager.default.fileExists(atPath: candidate.path) {
            candidate = programsDirectory.appendingPathComponent("\(base) (\(number)).\(ext)")
            number += 1
        }
        return candidate
    }
}
