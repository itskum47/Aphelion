// PortManager/Engine/PortEngine.swift
import Foundation

public final class PortEngine: Sendable {

    public init() {}

    public func fetchListeningPorts() async -> [PortItem] {
        return await withCheckedContinuation { continuation in
            let task = Process()
            task.launchPath = "/usr/sbin/lsof"
            task.arguments = ["-iTCP", "-sTCP:LISTEN", "-P", "-n"]

            let pipe = Pipe()
            task.standardOutput = pipe

            task.terminationHandler = { process in
                do {
                    guard let data = try pipe.fileHandleForReading.readToEnd() else {
                        continuation.resume(returning: [])
                        return
                    }
                    guard let output = String(data: data, encoding: .utf8) else {
                        continuation.resume(returning: [])
                        return
                    }

                    var ports = [PortItem]()
                    let lines = output.components(separatedBy: .newlines)

                    for line in lines.dropFirst() {
                        let parts = line.split(separator: " ", omittingEmptySubsequences: true)
                        guard parts.count >= 9 else { continue }

                        let processName = String(parts[0])
                        guard let pid = Int32(parts[1]) else { continue }

                        let namePart = String(parts[8]) // e.g. "*:8080" or "127.0.0.1:8080"
                        if let colonRange = namePart.range(of: ":", options: .backwards) {
                            let portStr = String(namePart[colonRange.upperBound...])
                            if let port = Int(portStr) {
                                ports.append(PortItem(port: port, protocolName: "TCP", pid: pid, processName: processName))
                            }
                        }
                    }

                    continuation.resume(returning: ports.sorted { $0.port < $1.port })
                } catch {
                    continuation.resume(returning: [])
                }
            }

            do {
                try task.run()
            } catch {
                continuation.resume(returning: [])
            }
        }
    }

    public func killProcess(pid: Int32) -> Bool {
        return kill(pid, SIGKILL) == 0
    }
}
