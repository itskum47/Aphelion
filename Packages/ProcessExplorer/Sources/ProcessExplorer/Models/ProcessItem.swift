// ProcessExplorer/Models/ProcessInfo.swift
import Foundation

public struct ProcessItem: Identifiable, Hashable, Sendable {
    public let id: Int32 // pid
    public let name: String
    public let cpuUsage: Double // percentage
    public let memoryUsage: UInt64 // bytes
    public let threadCount: Int

    public init(id: Int32, name: String, cpuUsage: Double, memoryUsage: UInt64, threadCount: Int) {
        self.id = id
        self.name = name
        self.cpuUsage = cpuUsage
        self.memoryUsage = memoryUsage
        self.threadCount = threadCount
    }
}
