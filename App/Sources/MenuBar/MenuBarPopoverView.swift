// App/Sources/MenuBar/MenuBarPopoverView.swift
// SwiftUI content for the menu bar popover.
// Shows quick stats and shortcuts to all major modules.

import SwiftUI
import Core

struct MenuBarPopoverView: View {

    let onSettingsTapped: () -> Void

    @State private var runningModuleCount = 0

    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView

            Divider()

            // Quick actions
            quickActionsView

            Divider()

            // Module status row
            moduleStatusView

            Divider()

            // Footer
            footerView
        }
        .frame(width: 300, height: 360)
        .background(.ultraThinMaterial)
    }

    // MARK: - Subviews

    private var headerView: some View {
        HStack(spacing: 10) {
            Image(nsImage: NSImage(named: "AppIcon") ?? NSImage())
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 32, height: 32)
                // Removed the blue background to let the custom icon shine

            VStack(alignment: .leading, spacing: 2) {
                Text("Aphelion")
                    .font(.headline)
                Text("Active & Running")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var quickActionsView: some View {
        VStack(spacing: 2) {
            QuickActionRow(
                icon: "magnifyingglass",
                title: "Command Palette",
                shortcut: "⌥Space",
                action: { NotificationCenter.default.post(name: .mptShowCommandPalette, object: nil) }
            )
            QuickActionRow(
                icon: "clipboard",
                title: "Clipboard History",
                shortcut: "⌥⌘V",
                action: { NotificationCenter.default.post(name: .mptShowClipboardHistory, object: nil) }
            )
            QuickActionRow(
                icon: "text.viewfinder",
                title: "OCR Capture",
                shortcut: "⌥⌘O",
                action: { NotificationCenter.default.post(name: Notification.Name("com.macpowertoys.showOCR"), object: nil) }
            )
            QuickActionRow(
                icon: "sparkles",
                title: "AI Assistant",
                shortcut: "⌥⌘A",
                action: { NotificationCenter.default.post(name: .mptShowAIAssistant, object: nil) }
            )
        }
        .padding(.vertical, 6)
    }

    private var moduleStatusView: some View {
        HStack {
            Label {
                Text("\(runningModuleCount) modules active")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } icon: {
                Circle()
                    .fill(.green)
                    .frame(width: 6, height: 6)
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .task {
            let status = await ModuleRegistry.shared.runningStatus()
            runningModuleCount = status.values.filter { $0 }.count
        }
    }

    private var footerView: some View {
        HStack {
            Button(action: onSettingsTapped) {
                Label("Settings", systemImage: "gear")
                    .font(.callout)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)

            Spacer()

            Button(action: { NSApp.terminate(nil) }) {
                Label("Quit", systemImage: "power")
                    .font(.callout)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}

// MARK: - QuickActionRow

private struct QuickActionRow: View {
    let icon: String
    let title: String
    let shortcut: String
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.callout)
                    .frame(width: 20)
                    .foregroundStyle(Color.accentColor)

                Text(title)
                    .font(.callout)

                Spacer()

                Text(shortcut)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 7)
            .background(isHovered ? Color.primary.opacity(0.06) : .clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.1)) {
                isHovered = hovering
            }
        }
    }
}
