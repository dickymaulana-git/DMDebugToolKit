import Foundation
import Security

enum DebugStorageReset {

    /// Menghapus semua storage app: cache, tmp, UserDefaults, dan Keychain.
    /// Documents dan database tidak disentuh.
    /// Mengembalikan daftar error (kosong berarti berhasil semua).
    static func clearAllAppStorage() -> [String] {
        var failures: [String] = []
        let fileManager = FileManager.default

        // 1. HTTP cache
        URLCache.shared.removeAllCachedResponses()

        // 2. Library/Caches
        if let cachesURL = fileManager.urls(
            for: .cachesDirectory,
            in: .userDomainMask
        ).first {
            failures += removeContents(of: cachesURL, fileManager: fileManager)
        }

        // 3. tmp
        failures += removeContents(
            of: fileManager.temporaryDirectory,
            fileManager: fileManager
        )

        // 4. UserDefaults milik app ini
        if let bundleID = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: bundleID)
        }

        // 5. Keychain milik app ini (token, credential, dll.)
        let secClasses = [
            kSecClassGenericPassword,
            kSecClassInternetPassword
        ]

        for secClass in secClasses {
            let status = SecItemDelete(
                [kSecClass as String: secClass] as CFDictionary
            )

            if status != errSecSuccess && status != errSecItemNotFound {
                failures.append("Keychain error \(status)")
            }
        }

        return failures
    }

    private static func removeContents(
        of directory: URL,
        fileManager: FileManager
    ) -> [String] {
        guard let items = try? fileManager.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil,
            options: []
        ) else {
            return ["Could not read \(directory.lastPathComponent)"]
        }

        var failures: [String] = []

        for item in items {
            do {
                try fileManager.removeItem(at: item)
            } catch {
                failures.append(item.lastPathComponent)
            }
        }

        return failures
    }
}

extension Notification.Name {
    static let debugSessionDidClear = Notification.Name("debugSessionDidClear")
}
