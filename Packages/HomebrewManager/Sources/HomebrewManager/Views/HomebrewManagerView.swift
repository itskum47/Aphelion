// HomebrewManager/Views/HomebrewManagerView.swift
import SwiftUI

public struct HomebrewManagerView: View {
    @State private var packages: [BrewPackage] = []
    @State private var isLoading = false
    @State private var statusMessage: String?
    @State private var searchText = ""

    private let engine = HomebrewEngine()

    public init() {}

    var filteredPackages: [BrewPackage] {
        if searchText.isEmpty {
            return packages
        } else {
            return packages.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Homebrew Manager")
                    .font(.headline)

                Spacer()

                if isLoading {
                    ProgressView().controlSize(.small)
                        .padding(.trailing)
                }

                Button("Update") {
                    updateBrew()
                }
                .disabled(isLoading)

                Button("Upgrade All") {
                    upgradeAll()
                }
                .disabled(isLoading)
            }
            .padding()
            .background(Color(nsColor: .windowBackgroundColor))

            Divider()

            if !engine.isBrewInstalled() {
                VStack(spacing: 10) {
                    Spacer()
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                    Text("Homebrew is not installed.")
                        .font(.headline)
                    Text("Please install Homebrew to use this module.")
                        .foregroundColor(.secondary)
                    Spacer()
                }
            } else {
                Table(filteredPackages) {
                    TableColumn("Name") { pkg in
                        Text(pkg.name)
                            .font(.system(.body, design: .monospaced))
                    }
                    TableColumn("Version", value: \.version)
                }
                .searchable(text: $searchText, prompt: "Search packages")
            }

            if let msg = statusMessage {
                Divider()
                HStack {
                    Text(msg)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding(8)
                .background(Color(nsColor: .windowBackgroundColor))
            }
        }
        .frame(minWidth: 600, minHeight: 400)
        .onAppear {
            if engine.isBrewInstalled() {
                loadPackages()
            }
        }
    }

    private func loadPackages() {
        isLoading = true
        statusMessage = "Loading installed packages..."

        Task {
            do {
                let list = try await engine.listInstalledPackages()
                await MainActor.run {
                    self.packages = list
                    self.isLoading = false
                    self.statusMessage = "\(list.count) packages installed."
                }
            } catch {
                await MainActor.run {
                    self.statusMessage = "Error: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }

    private func updateBrew() {
        isLoading = true
        statusMessage = "Running 'brew update'..."

        Task {
            do {
                _ = try await engine.updateBrew()
                await MainActor.run {
                    self.statusMessage = "Update complete."
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.statusMessage = "Update failed: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }

    private func upgradeAll() {
        self.statusMessage = "Upgrading all packages..."
        Task {
            do {
                _ = try await engine.upgradeAll()
                await MainActor.run {
                    self.statusMessage = "Upgrade complete."
                    self.isLoading = false
                    loadPackages()
                }
            } catch {
                await MainActor.run {
                    self.statusMessage = "Upgrade Error: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
}
