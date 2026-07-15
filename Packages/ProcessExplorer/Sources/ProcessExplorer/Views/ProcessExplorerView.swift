// ProcessExplorer/Views/ProcessExplorerView.swift
import SwiftUI

public struct ProcessExplorerView: View {
    @State private var processes: [ProcessItem] = []
    @State private var searchText = ""
    @State private var sortOrder = [KeyPathComparator(\ProcessItem.memoryUsage, order: .reverse)]
    private let engine = ProcessEngine()
    private let timer = Timer.publish(every: 2.0, on: .main, in: .common).autoconnect()

    public init() {}

    var filteredProcesses: [ProcessItem] {
        let filtered = searchText.isEmpty ? processes : processes.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            String($0.id).contains(searchText)
        }
        return filtered.sorted(using: sortOrder)
    }

    public var body: some View {
        VStack(spacing: 0) {
            // Toolbar equivalent
            HStack {
                Text("Process Explorer")
                    .font(.headline)
                Spacer()
                TextField("Search (PID or Name)", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 200)
            }
            .padding()
            .background(Color(nsColor: .windowBackgroundColor))

            Divider()

            Table(filteredProcesses, sortOrder: $sortOrder) {
                TableColumn("PID", value: \.id) { item in
                    Text("\(item.id)")
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                .width(min: 50, max: 80)

                TableColumn("Name", value: \.name) { item in
                    Text(item.name)
                        .fontWeight(.medium)
                }
                .width(min: 150, ideal: 200)

                TableColumn("Memory", value: \.memoryUsage) { item in
                    Text(ByteCountFormatter.string(fromByteCount: Int64(item.memoryUsage), countStyle: .memory))
                        .monospacedDigit()
                }
                .width(min: 80, max: 100)

                TableColumn("Threads", value: \.threadCount) { item in
                    Text("\(item.threadCount)")
                        .monospacedDigit()
                }
                .width(min: 60, max: 80)

                TableColumn("Action") { item in
                    Button("Kill") {
                        if engine.killProcess(pid: item.id) {
                            refresh()
                        }
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.red)
                }
                .width(60)
            }
            .background(Color(nsColor: .textBackgroundColor))
        }
        .onAppear {
            refresh()
        }
        .onReceive(timer) { _ in
            refresh()
        }
        .frame(minWidth: 600, minHeight: 400)
    }

    private func refresh() {
        Task {
            // Using Task allows moving this off main thread if needed later
            let current = await engine.fetchProcesses()
            await MainActor.run {
                self.processes = current
            }
        }
    }
}
