// HomebrewManager/Engine/HomebrewEngine.swift
import Foundation

public struct BrewPackage: Identifiable, Sendable {
    public let id = UUID()
    public let name: String
    public let version: String

    public init(name: String, version: String) {
        self.name = name
        self.version = version
    }
}

public final class HomebrewEngine: Sendable {

    public init() {}

    private var brewExecutable: String {
        if FileManager.default.fileExists(atPath: "/opt/homebrew/bin/brew") {
            return "/opt/homebrew/bin/brew"
        }
        return "/usr/local/bin/brew"
    }

    public func isBrewInstalled() -> Bool {
        return FileManager.default.fileExists(atPath: brewExecutable)
    }

    public func listInstalledPackages() async throws -> [BrewPackage] {
        guard isBrewInstalled() else { throw NSError(domain: "Homebrew", code: 1, userInfo: [NSLocalizedDescriptionKey: "Homebrew not found"]) }

        let output = try await runBrew(arguments: ["info", "--installed", "--json=v2"])

        guard let data = output.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let formulae = json["formulae"] as? [[String: Any]],
              let casks = json["casks"] as? [[String: Any]] else {
            return []
        }

        var packages = [BrewPackage]()

        for f in formulae {
            if let name = f["name"] as? String,
               let versions = f["versions"] as? [String: Any],
               let stable = versions["stable"] as? String {
                packages.append(BrewPackage(name: name, version: stable))
            }
        }

        for c in casks {
            if let name = c["token"] as? String,
               let version = c["version"] as? String {
                packages.append(BrewPackage(name: name, version: version))
            }
        }

        return packages.sorted { $0.name < $1.name }
    }

    public func updateBrew() async throws -> String {
        return try await runBrew(arguments: ["update"])
    }

    public func upgradeAll() async throws -> String {
        return try await runBrew(arguments: ["upgrade"])
    }

    private func runBrew(arguments: [String]) async throws -> String {
        return try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: brewExecutable)
            process.arguments = arguments

            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = pipe

            process.terminationHandler = { process in
                do {
                    guard let data = try pipe.fileHandleForReading.readToEnd() else {
                        if process.terminationStatus == 0 {
                            continuation.resume(returning: "")
                        } else {
                            continuation.resume(throwing: NSError(domain: "Homebrew", code: Int(process.terminationStatus), userInfo: [NSLocalizedDescriptionKey: "Unknown error"]))
                        }
                        return
                    }
                    let output = String(data: data, encoding: .utf8) ?? ""

                    if process.terminationStatus == 0 {
                        continuation.resume(returning: output)
                    } else {
                        continuation.resume(throwing: NSError(domain: "Homebrew", code: Int(process.terminationStatus), userInfo: [NSLocalizedDescriptionKey: output]))
                    }
                } catch {
                    continuation.resume(throwing: error)
                }
            }

            do {
                try process.run()
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
