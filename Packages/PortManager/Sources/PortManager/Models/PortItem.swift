// PortManager/Models/PortItem.swift
import Foundation

public struct PortItem: Identifiable, Hashable, Sendable {
    public let id: String // e.g., "8080-tcp"
    public let port: Int
    public let protocolName: String
    public let pid: Int32
    public let processName: String

    public init(port: Int, protocolName: String, pid: Int32, processName: String) {
        self.id = "\(port)-\(protocolName)-\(pid)"
        self.port = port
        self.protocolName = protocolName
        self.pid = pid
        self.processName = processName
    }
}
