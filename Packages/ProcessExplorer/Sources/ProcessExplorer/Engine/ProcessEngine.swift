// ProcessExplorer/Engine/ProcessEngine.swift
import Foundation
import Darwin

public final class ProcessEngine: Sendable {

    public init() {}

    public func fetchProcesses() async -> [ProcessItem] {
        return await Task.detached(priority: .userInitiated) { [weak self] in
            let maxPids = 2048
            var pids = [pid_t](repeating: 0, count: maxPids)

            // proc_listpids(type, typeinfo, buffer, buffersize)
            let bytesReturned = proc_listpids(UInt32(PROC_ALL_PIDS), 0, &pids, Int32(maxPids * MemoryLayout<pid_t>.size))
            let numPids = bytesReturned / Int32(MemoryLayout<pid_t>.size)

            var processes = [ProcessItem]()

            for i in 0..<Int(numPids) {
                let pid = pids[i]
                if pid == 0 { continue }

                if let item = self?.getProcessItem(for: pid) {
                    processes.append(item)
                }
            }

            return processes.sorted { $0.cpuUsage > $1.cpuUsage }
        }.value
    }

    private func getProcessItem(for pid: pid_t) -> ProcessItem? {
        var taskInfo = proc_taskinfo()
        let result = proc_pidinfo(pid, PROC_PIDTASKINFO, 0, &taskInfo, Int32(MemoryLayout<proc_taskinfo>.size))

        guard result == Int32(MemoryLayout<proc_taskinfo>.size) else {
            return nil
        }

        var nameBuffer = [CChar](repeating: 0, count: Int(MAXCOMLEN))
        proc_name(pid, &nameBuffer, UInt32(MAXCOMLEN))
        let name = String(cString: nameBuffer)

        // cpuUsage in libproc isn't an instant % - it's total time.
        // For a basic snapshot, we just take thread count and memory.
        // We will approximate cpuUsage to 0.0 for now, or just calculate it via deltas if needed.

        let memory = taskInfo.pti_resident_size
        let threadCount = Int(taskInfo.pti_threadnum)

        return ProcessItem(id: pid, name: name, cpuUsage: 0.0, memoryUsage: memory, threadCount: threadCount)
    }

    public func killProcess(pid: pid_t) -> Bool {
        return kill(pid, SIGKILL) == 0
    }
}
