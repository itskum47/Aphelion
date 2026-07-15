// App/Sources/Settings/SettingsView.swift
// Main Settings window — module toggles, shortcut configuration, and global preferences.

import SwiftUI
import Core

struct SettingsView: View {

    @EnvironmentObject private var settings: SettingsStore
    @State private var selectedSection: SettingsSection = .general

    var body: some View {
        NavigationSplitView {
            sidebarView
        } detail: {
            detailView
        }
        .navigationSplitViewStyle(.balanced)
    }

    // MARK: - Sidebar

    private var sidebarView: some View {
        List(SettingsSection.allCases, id: \.self, selection: $selectedSection) { section in
            Label(section.title, systemImage: section.icon)
                .tag(section)
        }
        .listStyle(.sidebar)
        .navigationTitle("Aphelion")
        .frame(minWidth: 200)
    }

    // MARK: - Detail

    @ViewBuilder
    private var detailView: some View {
        switch selectedSection {
        case .general:
            GeneralSettingsView()
        case .modules:
            ModulesSettingsView()
        case .shortcuts:
            ShortcutsSettingsView()
        case .appearance:
            AppearanceSettingsView()
        case .updates:
            UpdatesSettingsView()
        case .about:
            AboutView()
        }
    }
}

// MARK: - SettingsSection

enum SettingsSection: String, CaseIterable {
    case general, modules, shortcuts, appearance, updates, about

    var title: String {
        switch self {
        case .general: "General"
        case .modules: "Modules"
        case .shortcuts: "Shortcuts"
        case .appearance: "Appearance"
        case .updates: "Updates"
        case .about: "About"
        }
    }

    var icon: String {
        switch self {
        case .general: "gear"
        case .modules: "square.grid.3x3"
        case .shortcuts: "keyboard"
        case .appearance: "paintbrush"
        case .updates: "arrow.triangle.2.circlepath"
        case .about: "info.circle"
        }
    }
}

// MARK: - GeneralSettingsView

struct GeneralSettingsView: View {
    @EnvironmentObject private var settings: SettingsStore
    @State private var launchAtLogin: Bool = true

    var body: some View {
        Form {
            Section("Startup") {
                Toggle("Launch at login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, new in
                        settings.set(new, for: .launchAtLogin)
                        LaunchAtLoginManager.setEnabled(new)
                    }
            }

            Section("Menu Bar") {
                Toggle("Show menu bar icon", isOn: Binding(
                    get: { settings.get(.menuBarIconEnabled, default: true) },
                    set: { settings.set($0, for: .menuBarIconEnabled) }
                ))
            }

            Section("Clipboard History") {
                HStack {
                    Text("Maximum items")
                    Spacer()
                    TextField("1000", value: Binding(
                        get: { settings.get(.clipboardMaxItems, default: 1000) as Int },
                        set: { settings.set($0, for: .clipboardMaxItems) }
                    ), format: .number)
                    .frame(width: 80)
                    .textFieldStyle(.roundedBorder)
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("General")
        .padding()
        .onAppear {
            launchAtLogin = settings.get(.launchAtLogin, default: true)
        }
    }
}

// MARK: - ModulesSettingsView

struct ModulesSettingsView: View {
    @EnvironmentObject private var settings: SettingsStore
    @State private var moduleInfos: [ModuleInfo] = []

    private let allModules: [(id: String, name: String, desc: String, icon: String)] = [
        ("commandPalette", "Command Palette", "App launcher, calculator, file search", "magnifyingglass"),
        ("clipboard", "Clipboard History", "Persistent clipboard with search and encryption", "clipboard"),
        ("windowManager", "Window Manager", "Keyboard and mouse-driven window snapping", "rectangle.split.2x2"),
        ("ocr", "OCR Tools", "Capture text from anywhere on screen", "text.viewfinder"),
        ("imageTools", "Image Tools", "Compress, convert, and optimize images", "photo"),
        ("powerRename", "Power Rename", "Batch file renaming with regex support", "textformat"),
        ("fileUtilities", "File Utilities", "Secure delete, hashes, duplicate finder", "folder"),
        ("processExplorer", "Process Explorer", "Monitor and manage running processes", "cpu"),
        ("portManager", "Port Manager", "View and kill processes by port", "network"),
        ("hostsManager", "Hosts Manager", "Edit /etc/hosts without Terminal", "server.rack"),
        ("screenshotTools", "Screenshot Tools", "Capture, annotate, and record the screen", "camera.viewfinder"),
        ("developerToolbox", "Developer Toolbox", "JSON, UUID, hash, color picker, and more", "hammer"),
        ("homebrewManager", "Homebrew Manager", "Browse and manage Homebrew packages", "mug"),
        ("aiAssistant", "AI Assistant", "Local LLM inference with privacy-first design", "sparkles"),
        ("pluginSystem", "Plugin System", "Extend Aphelion with community plugins", "puzzlepiece.extension"),
    ]

    var body: some View {
        List(allModules, id: \.id) { module in
            ModuleToggleRow(
                moduleID: module.id,
                name: module.name,
                description: module.desc,
                icon: module.icon,
                isEnabled: Binding(
                    get: { settings.isModuleEnabled(module.id) },
                    set: { enabled in
                        Task {
                            if enabled {
                                await ModuleRegistry.shared.enableModule(id: module.id)
                            } else {
                                await ModuleRegistry.shared.disableModule(id: module.id)
                            }
                        }
                    }
                )
            )
        }
        .listStyle(.inset)
        .navigationTitle("Modules")
    }
}

// MARK: - ModuleToggleRow

private struct ModuleToggleRow: View {
    let moduleID: String
    let name: String
    let description: String
    let icon: String
    @Binding var isEnabled: Bool

    var body: some View {
        Toggle(isOn: $isEnabled) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(isEnabled ? Color.accentColor : .secondary)
                    .frame(width: 32, height: 32)
                    .background(
                        (isEnabled ? Color.accentColor : Color.secondary).opacity(0.1),
                        in: RoundedRectangle(cornerRadius: 8)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .font(.callout)
                        .fontWeight(.medium)
                    Text(description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Placeholder Settings Sections

struct ShortcutsSettingsView: View {
    var body: some View {
        Text("Shortcut configuration — coming in Phase 2")
            .foregroundStyle(.secondary)
            .navigationTitle("Shortcuts")
    }
}

struct AppearanceSettingsView: View {
    var body: some View {
        Text("Appearance settings — coming in Phase 2")
            .foregroundStyle(.secondary)
            .navigationTitle("Appearance")
    }
}

struct UpdatesSettingsView: View {
    var body: some View {
        Text("Sparkle update settings — coming in Phase 2")
            .foregroundStyle(.secondary)
            .navigationTitle("Updates")
    }
}

// MARK: - AboutView

struct AboutView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(nsImage: NSImage(named: "AppIcon") ?? NSImage())
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 80, height: 80)

            Text("Aphelion")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Version 1.0.0")
                .font(.callout)
                .foregroundStyle(.secondary)

            Text("An open-source macOS utility toolkit.\nBuilt with Swift, for the Mac.")
                .font(.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            HStack(spacing: 20) {
                Link("GitHub", destination: URL(string: "https://github.com/macpowertoys/macpowertoys")!)
                Link("License (MIT)", destination: URL(string: "https://opensource.org/licenses/MIT")!)
            }
            .font(.callout)
        }
        .padding()
        .navigationTitle("About")
    }
}

// MARK: - LaunchAtLoginManager

/// Thin wrapper around SMAppService for login item management.
enum LaunchAtLoginManager {
    static func setEnabled(_ enabled: Bool) {
        // Implemented in Phase 2 when SMAppService plist is configured
    }
}
