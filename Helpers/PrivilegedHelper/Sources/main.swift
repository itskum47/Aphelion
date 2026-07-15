// Helpers/PrivilegedHelper/Sources/main.swift
// Privileged helper daemon (runs as root via SMAppService).
// This is the ONLY process that touches /etc/hosts, performs secure deletes, or flushes DNS.
//
// Security model:
// - Connection accepted ONLY from the main app (verified by Team ID in Info.plist)
// - All path inputs validated (no path traversal, no system paths for delete)
// - /etc/hosts write is atomic (write to temp file, then rename)

import Foundation

// Register XPC listener and run the helper's run loop
let delegate = PrivilegedHelperDelegate()
let listener = NSXPCListener(machServiceName: "com.macpowertoys.PrivilegedHelper")
listener.delegate = delegate
listener.resume()

// Block the main thread (required for XPC listeners)
RunLoop.main.run()
