//
//  PushyEnvironment.swift
//  Pushy
//
//  Created by Pushy on 10/11/16.
//  Copyright © 2016 Pushy. All rights reserved.
//
//  Modified to support macOS

import Foundation
#if os(macOS)
import Security
#endif

class PushyEnvironment : NSObject {
    static func getEnvironmentString() -> String {
        // Support for iOS Simulator (Apple Silicon M1, M2, and T2 Macs)
        #if targetEnvironment(simulator)
            return "development"
        #endif

        #if os(iOS)
        // Get embedded provision dictionary
        if let mobileProvision = getMobileProvision() {
            // Get entitlements dictionary
            let entitlements = mobileProvision.object(forKey: "Entitlements") as? NSDictionary
            // Check aps-environment variable for "development" as its value
            if let apsEnvironment = entitlements?["aps-environment"] as? NSString, apsEnvironment.isEqual(to: "development") {
                // This is indeed development
                return "development"
            }
        }
        #elseif os(macOS)
        // macOS: Check entitlements from code signature
        if let entitlements = getMacOSEntitlements() {
            // Check aps-environment entitlement
            if let apsEnvironment = entitlements["aps-environment"] as? String, apsEnvironment == "development" {
                return "development"
            }
        }
        #endif

        // Default to production (safer this way)
        return "production"
    }

    #if os(iOS)
    static func getMobileProvision() -> NSDictionary? {
        // Prepare mobile provision
        var mobileProvision : NSDictionary? = nil

        // Build path to embedded provision in bundle
        let provisioningPath = Bundle.main.path(forResource:"embedded", ofType: "mobileprovision")

        // Can't find for some reason?
        if provisioningPath == nil {
            return nil
        }

        // NSISOLatin1 keeps the binary wrapper from being parsed as unicode and dropped as invalid
        let binaryString: NSString?

        do {
            // Read file using isoLatin1 encoding
            binaryString = try NSString(contentsOfFile: provisioningPath!, encoding: String.Encoding.isoLatin1.rawValue)
        } catch _ {
            return nil
        }

        // Scan the XML file from string
        let scanner = Scanner(string: binaryString! as String)

        // Scan up to the <plist
        var ok = scanner.scanUpTo("<plist", into: nil)

        // Failed?
        if !ok {
            return nil
        }

        // Prepare string of interesting properties
        var plistString : NSString? = ""

        // Scan up to the closing </plist> tag
        ok = scanner.scanUpTo("</plist>", into: &plistString)

        // Failed?
        if !ok {
            return nil
        }

        // Prepare a new string with opening and closing <plist> tags
        let newString = (plistString! as String) + "</plist>"

        // Convert latin1 string back to utf-8!
        if let plistdata_latin1 = newString.data(using: .isoLatin1) {
            do {
                // Actually parse the plist XML into a dictionary
                mobileProvision = try PropertyListSerialization.propertyList(from: plistdata_latin1, options: PropertyListSerialization.MutabilityOptions(), format: nil) as? NSDictionary
            }
            catch {
                return nil
            }
        }

        // If succeeded, return the provision
        return mobileProvision
    }
    #elseif os(macOS)
    static func getMacOSEntitlements() -> [String: Any]? {
        // Get the current executable URL
        guard let executableURL = Bundle.main.executableURL else {
            return nil
        }

        // Create a static code object from the executable
        var staticCode: SecStaticCode?
        var status = SecStaticCodeCreateWithPath(executableURL as CFURL, [], &staticCode)

        if status != errSecSuccess {
            return nil
        }

        // Copy the code signature information
        var information: CFDictionary?
        status = SecCodeCopySigningInformation(staticCode!, SecCSFlags(rawValue: kSecCSSigningInformation), &information)

        if status != errSecSuccess {
            return nil
        }

        // Extract entitlements from the signing information
        if let info = information as? [String: Any],
           let entitlements = info[kSecCodeInfoEntitlementsDict as String] as? [String: Any] {
            return entitlements
        }

        return nil
    }
    #endif
}
