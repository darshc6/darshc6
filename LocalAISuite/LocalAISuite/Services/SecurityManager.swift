//
//  SecurityManager.swift
//  LocalAISuite
//
//  Security and encryption services
//

import Foundation
import CryptoKit
import LocalAuthentication

// MARK: - Security Manager
class SecurityManager {
    static let shared = SecurityManager()

    private let keychain = KeychainManager()
    private let fileEncryption = FileEncryptionManager()

    private init() {}

    // MARK: - Biometric Authentication
    func authenticateWithBiometrics(reason: String) async throws -> Bool {
        let context = LAContext()
        var error: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            throw SecurityError.biometricsNotAvailable
        }

        return try await context.evaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            localizedReason: reason
        )
    }

    // MARK: - Data Encryption
    func encryptData(_ data: Data, withKey key: String) throws -> Data {
        return try fileEncryption.encrypt(data, withKey: key)
    }

    func decryptData(_ data: Data, withKey key: String) throws -> Data {
        return try fileEncryption.decrypt(data, withKey: key)
    }

    // MARK: - Secure Storage
    func saveSecurely(_ data: Data, forKey key: String) throws {
        try keychain.save(data, forKey: key)
    }

    func loadSecurely(forKey key: String) throws -> Data? {
        return try keychain.load(forKey: key)
    }

    func deleteSecurely(forKey key: String) throws {
        try keychain.delete(forKey: key)
    }
}

// MARK: - Keychain Manager
class KeychainManager {
    func save(_ data: Data, forKey key: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]

        SecItemDelete(query as CFDictionary)

        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw SecurityError.keychainError(status)
        }
    }

    func load(forKey key: String) throws -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        if status == errSecItemNotFound {
            return nil
        }

        guard status == errSecSuccess else {
            throw SecurityError.keychainError(status)
        }

        return result as? Data
    }

    func delete(forKey key: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]

        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw SecurityError.keychainError(status)
        }
    }
}

// MARK: - File Encryption Manager
class FileEncryptionManager {
    func encrypt(_ data: Data, withKey keyString: String) throws -> Data {
        let key = SymmetricKey(data: SHA256.hash(data: keyString.data(using: .utf8)!))

        let sealedBox = try AES.GCM.seal(data, using: key)

        guard let combined = sealedBox.combined else {
            throw SecurityError.encryptionFailed
        }

        return combined
    }

    func decrypt(_ data: Data, withKey keyString: String) throws -> Data {
        let key = SymmetricKey(data: SHA256.hash(data: keyString.data(using: .utf8)!))

        let sealedBox = try AES.GCM.SealedBox(combined: data)
        return try AES.GCM.open(sealedBox, using: key)
    }

    // MARK: - File Operations
    func encryptFile(at url: URL, withKey key: String) throws {
        let data = try Data(contentsOf: url)
        let encrypted = try encrypt(data, withKey: key)
        try encrypted.write(to: url, options: .atomic)
    }

    func decryptFile(at url: URL, withKey key: String) throws -> Data {
        let encrypted = try Data(contentsOf: url)
        return try decrypt(encrypted, withKey: key)
    }
}

// MARK: - Security Errors
enum SecurityError: LocalizedError {
    case biometricsNotAvailable
    case authenticationFailed
    case keychainError(OSStatus)
    case encryptionFailed
    case decryptionFailed

    var errorDescription: String? {
        switch self {
        case .biometricsNotAvailable:
            return "Biometric authentication is not available on this device"
        case .authenticationFailed:
            return "Authentication failed"
        case .keychainError(let status):
            return "Keychain error: \(status)"
        case .encryptionFailed:
            return "Failed to encrypt data"
        case .decryptionFailed:
            return "Failed to decrypt data"
        }
    }
}

// MARK: - Secure Data Models
protocol SecureStorable: Codable {
    var encryptionKey: String { get }
}

extension SecureStorable {
    func saveSecurely() throws {
        let data = try JSONEncoder().encode(self)
        try SecurityManager.shared.saveSecurely(data, forKey: encryptionKey)
    }

    static func loadSecurely<T: SecureStorable>(forKey key: String) throws -> T? {
        guard let data = try SecurityManager.shared.loadSecurely(forKey: key) else {
            return nil
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
