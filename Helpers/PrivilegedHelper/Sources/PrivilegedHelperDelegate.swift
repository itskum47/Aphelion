// Helpers/PrivilegedHelper/Sources/PrivilegedHelperDelegate.swift
// NSXPCListenerDelegate that validates connections and creates service objects.

import Foundation

final class PrivilegedHelperDelegate: NSObject, NSXPCListenerDelegate {

    func listener(
        _ listener: NSXPCListener,
        shouldAcceptNewConnection newConnection: NSXPCConnection
    ) -> Bool {

        var token = newConnection.auditToken
        let tokenData = Data(bytes: &token, count: MemoryLayout.size(ofValue: token))
        let attributes = [kSecGuestAttributeAudit: tokenData] as CFDictionary

        var guestCode: SecCode?
        guard SecCodeCopyGuestWithAttributes(nil, attributes, [], &guestCode) == errSecSuccess,
              let validCode = guestCode else {
            return false
        }

        var requirement: SecRequirement?
        let reqString = "identifier \"com.macpowertoys.app\" and anchor apple generic" as CFString
        guard SecRequirementCreateWithString(reqString, [], &requirement) == errSecSuccess,
              let validReq = requirement else {
            return false
        }

        guard SecCodeCheckValidity(validCode, [], validReq) == errSecSuccess else {
            return false
        }

        newConnection.exportedInterface = NSXPCInterface(
            with: PrivilegedHelperProtocol.self
        )

        let serviceObject = PrivilegedHelperService()
        newConnection.exportedObject = serviceObject

        newConnection.resume()
        return true
    }
}
