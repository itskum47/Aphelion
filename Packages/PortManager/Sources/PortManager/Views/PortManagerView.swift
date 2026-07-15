// PortManager/Views/PortManagerView.swift
import SwiftUI

public struct PortManagerView: View {
    @State private var ports: [PortItem] = []
    @State private var searchText = ""
    @State private var sortOrder = [KeyPathComparator(\PortItem.port)]
    private let engine = PortEngine()

    public init() {}

    var filteredPorts: [PortItem] {
        let filtered = searchText.isEmpty ? ports : ports.filter {
            $0.processName.localizedCaseInsensitiveContains(searchText) ||
            String($0.port).contains(searchText)
        }
        return filtered.sorted(using: sortOrder)
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Port Manager")
                    .font(.headline)
                Spacer()
                TextField("Search (Port or Process)", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 200)
                Button(action: refresh) {
                    Image(systemName: "arrow.clockwise")
                }
                .help("Refresh")
            }
            .padding()
            .background(Color(nsColor: .windowBackgroundColor))

            Divider()

            Table(filteredPorts, sortOrder: $sortOrder) {
                TableColumn("Port", value: \.port) { item in
                    Text("\(item.port)")
                        .monospacedDigit()
                        .fontWeight(.bold)
                }
                .width(min: 60, max: 80)

                TableColumn("Protocol", value: \.protocolName) { item in
                    Text(item.protocolName)
                        .foregroundStyle(.secondary)
                }
                .width(min: 60, max: 80)

                TableColumn("Process", value: \.processName) { item in
                    Text(item.processName)
                }
                .width(min: 150, ideal: 200)

                TableColumn("PID", value: \.pid) { item in
                    Text("\(item.pid)")
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                .width(min: 60, max: 80)

                TableColumn("Action") { item in
                    Button("Kill Process") {
                        if engine.killProcess(pid: item.pid) {
                            // slight delay to allow process to actually die before refresh
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                refresh()
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.red)
                }
                .width(100)
            }
            .background(Color(nsColor: .textBackgroundColor))
        }
        .onAppear {
            refresh()
        }
        .frame(minWidth: 600, minHeight: 400)
    }

    private func refresh() {
        Task {
            let current = await engine.fetchListeningPorts()
            await MainActor.run {
                self.ports = current
            }
        }
    }
}
