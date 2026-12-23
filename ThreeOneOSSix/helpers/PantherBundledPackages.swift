import Foundation
import CryptoKit

// Offline resources are AES-GCM encrypted. The bundled key is extractable by a
// sufficiently skilled analyst; this is obfuscation, not tamper-proof secrecy.
enum PantherBundledPackages {
    private static let encryptionKey = Data([203, 242, 47, 15, 242, 47, 43, 206, 162, 21, 129, 199, 197, 38, 255, 220, 20, 23, 37, 241, 149, 111, 6, 21, 59, 133, 127, 74, 218, 122, 5, 179])
    private static let packageNames = ["package_0", "package_1", "package_2", "package_3"]

    static func project(named name: String) throws -> PatchProject {
        guard packageNames.contains(name),
              let url = Bundle.main.url(forResource: name, withExtension: "bin") else {
            throw ROJ4MenuError.missingPackage
        }
        let encrypted = try Data(contentsOf: url)
        guard encrypted.count > 28 else { throw ROJ4MenuError.invalidCatalog }
        let sealed = try AES.GCM.SealedBox(combined: encrypted)
        let clear = try AES.GCM.open(sealed, using: SymmetricKey(data: encryptionKey))
        return try PatchPackageCodec.decode(clear, password: nil).project
    }
}
