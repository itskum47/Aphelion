// App/Sources/Onboarding/OnboardingView.swift
// First-launch onboarding: module selection + guided permission setup.
// Stored as UserDefaults "hasCompletedOnboarding" when finished.

import SwiftUI
import Core

struct OnboardingView: View {

    @State private var currentStep: OnboardingStep = .welcome
    @State private var selectedModules: Set<String> = [
        "commandPalette", "clipboard", "windowManager", "developerToolbox", "ocr"
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Step content
            Group {
                switch currentStep {
                case .welcome:
                    WelcomeStep()
                case .selectModules:
                    SelectModulesStep(selectedModules: $selectedModules)
                case .permissions:
                    PermissionsStep(selectedModules: selectedModules)
                case .finished:
                    FinishedStep()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(.easeInOut(duration: 0.3), value: currentStep)

            // Navigation
            Divider()

            HStack {
                if currentStep != .welcome {
                    Button("Back") { currentStep = currentStep.previous }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                // Step dots
                HStack(spacing: 6) {
                    ForEach(OnboardingStep.allCases, id: \.self) { step in
                        Circle()
                            .fill(step == currentStep ? Color.accentColor : Color.secondary.opacity(0.3))
                            .frame(width: 6, height: 6)
                    }
                }

                Spacer()

                if currentStep == .finished {
                    Button("Get Started") { completeOnboarding() }
                        .buttonStyle(.borderedProminent)
                } else {
                    Button(currentStep == .permissions ? "Finish Setup" : "Continue") {
                        currentStep = currentStep.next
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(20)
        }
        .frame(width: 640, height: 480)
    }

    private func completeOnboarding() {
        // Save selected modules
        SettingsStore.shared.enabledModuleIDs = selectedModules

        // Mark onboarding done
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")

        // Start selected modules
        Task {
            await ModuleRegistry.shared.startEnabledModules()
        }

        // Close window
        NSApp.keyWindow?.close()
        NSApp.setActivationPolicy(.accessory)
    }
}

// MARK: - OnboardingStep

enum OnboardingStep: CaseIterable {
    case welcome, selectModules, permissions, finished

    var next: OnboardingStep {
        let all = OnboardingStep.allCases
        guard let index = all.firstIndex(of: self), index < all.count - 1 else { return self }
        return all[index + 1]
    }

    var previous: OnboardingStep {
        let all = OnboardingStep.allCases
        guard let index = all.firstIndex(of: self), index > 0 else { return self }
        return all[index - 1]
    }
}

// MARK: - Step Views

private struct WelcomeStep: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(nsImage: NSImage(named: "AppIcon") ?? NSImage())
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 96, height: 96)

            VStack(spacing: 8) {
                Text("Welcome to Aphelion")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("A powerful, open-source toolkit for macOS.\nBuilt to supercharge your workflow.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()
        }
        .padding(40)
    }
}

private struct SelectModulesStep: View {
    @Binding var selectedModules: Set<String>

    private let modules: [(id: String, name: String, icon: String, desc: String)] = [
        ("commandPalette", "Command Palette", "magnifyingglass", "App launcher & universal search"),
        ("clipboard", "Clipboard History", "clipboard", "Never lose copied content"),
        ("windowManager", "Window Manager", "rectangle.split.2x2", "Keyboard-driven window snapping"),
        ("ocr", "OCR Tools", "text.viewfinder", "Extract text from the screen"),
        ("developerToolbox", "Developer Toolbox", "hammer", "JSON, UUID, hashes & more"),
        ("screenshotTools", "Screenshot Tools", "camera.viewfinder", "Annotate & record the screen"),
        ("imageTools", "Image Tools", "photo", "Compress and convert images"),
        ("powerRename", "Power Rename", "textformat", "Batch rename with regex"),
        ("hostsManager", "Hosts Manager", "server.rack", "Edit /etc/hosts visually"),
        ("aiAssistant", "AI Assistant", "sparkles", "Local AI, privacy-first"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Choose Your Tools")
                .font(.title)
                .fontWeight(.bold)
                .padding(.horizontal, 32)
                .padding(.top, 24)

            Text("You can enable or disable any module later in Settings.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)

            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(modules, id: \.id) { module in
                        ModuleSelectionCard(
                            module: module,
                            isSelected: selectedModules.contains(module.id),
                            onToggle: {
                                if selectedModules.contains(module.id) {
                                    selectedModules.remove(module.id)
                                } else {
                                    selectedModules.insert(module.id)
                                }
                            }
                        )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
            }
        }
    }
}

private struct ModuleSelectionCard: View {
    let module: (id: String, name: String, icon: String, desc: String)
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 10) {
                Image(systemName: module.icon)
                    .font(.title3)
                    .frame(width: 28, height: 28)
                    .foregroundStyle(isSelected ? Color.accentColor : .secondary)

                VStack(alignment: .leading, spacing: 2) {
                    Text(module.name)
                        .font(.callout)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)

                    Text(module.desc)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? Color.accentColor : .secondary)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? Color.accentColor.opacity(0.1) : Color.primary.opacity(0.04))
                    .strokeBorder(
                        isSelected ? Color.accentColor.opacity(0.4) : Color.clear,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

private struct PermissionsStep: View {
    let selectedModules: Set<String>

    private var requiredPermissions: [(name: String, desc: String, icon: String, deepLink: String)] {
        var perms: [(String, String, String, String)] = []
        if selectedModules.contains("windowManager") {
            perms.append(("Accessibility", "Required for Window Manager to move and resize windows.", "accessibility", "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"))
        }
        if selectedModules.contains("screenshotTools") || selectedModules.contains("ocr") {
            perms.append(("Screen Recording", "Required for OCR and Screenshot Tools to capture screen content.", "camera.viewfinder", "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"))
        }
        return perms
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Permissions")
                .font(.title)
                .fontWeight(.bold)
                .padding(.horizontal, 32)
                .padding(.top, 24)

            if requiredPermissions.isEmpty {
                Spacer()
                Text("No special permissions required for your selected modules.")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                Spacer()
            } else {
                Text("The modules you selected need these permissions. We'll explain why before asking.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 32)

                VStack(spacing: 12) {
                    ForEach(requiredPermissions, id: \.name) { perm in
                        PermissionRow(
                            name: perm.name,
                            desc: perm.desc,
                            icon: perm.icon,
                            deepLink: perm.deepLink
                        )
                    }
                }
                .padding(.horizontal, 24)
            }

            Spacer()
        }
    }
}

private struct PermissionRow: View {
    let name: String
    let desc: String
    let icon: String
    let deepLink: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title2)
                .frame(width: 40, height: 40)
                .background(Color.accentColor.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                .foregroundStyle(Color.accentColor)

            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.callout)
                    .fontWeight(.medium)
                Text(desc)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button("Grant") {
                if let url = URL(string: deepLink) {
                    NSWorkspace.shared.open(url)
                }
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
        .padding(14)
        .background(.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct FinishedStep: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(.green)
                .symbolEffect(.bounce)

            VStack(spacing: 8) {
                Text("You're all set!")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Aphelion is ready.\nPress ⌥Space to open the Command Palette.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()
        }
        .padding(40)
    }
}
