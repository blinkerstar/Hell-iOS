import Foundation

struct PatchLibraryItem: Identifiable {
    let summary: PatchPackageSummary
    var project: PatchProject?
    var contentKey: Data?
    var packageURL: URL

    var id: UUID { summary.packageID }
    var isLocked: Bool { project == nil }
    var workspaceURL: URL? {
        PatchWorkspaceService.workspaceURL(projectID: id)
    }
}

struct PatchPasswordRequest: Identifiable {
    let summary: PatchPackageSummary
    var id: UUID { summary.packageID }
}

enum PatchProjectLibrary {
    static func packageRootURL(fileManager: FileManager = .default) throws -> URL {
        let base = try fileManager.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let root = base.appendingPathComponent("PatchProjects", isDirectory: true)
        try fileManager.createDirectory(at: root, withIntermediateDirectories: true)
        return root
    }

    static func backupRootURL(fileManager: FileManager = .default) throws -> URL {
        let root = try packageRootURL(fileManager: fileManager)
            .appendingPathComponent("Backups", isDirectory: true)
        try fileManager.createDirectory(at: root, withIntermediateDirectories: true)
        return root
    }

    static func load(fileManager: FileManager = .default) -> [PatchLibraryItem] {
        installBundledPackagesIfNeeded(fileManager: fileManager)
        guard let root = try? packageRootURL(fileManager: fileManager),
              let urls = try? fileManager.contentsOfDirectory(
                at: root,
                includingPropertiesForKeys: [.contentModificationDateKey, .fileSizeKey],
                options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants]
              ) else { return [] }

        var byID: [UUID: PatchLibraryItem] = [:]
        for url in urls where url.pathExtension.lowercased() == "3105" {
            do {
                let data = try readPackage(at: url)
                let summary = try PatchPackageCodec.inspect(data)
                let decoded: DecodedPatchPackage?
                if let contentKey = try PatchKeyStore.load(for: summary) {
                    decoded = try PatchPackageCodec.decode(data, contentKey: contentKey)
                } else if summary.isPasswordProtected {
                    decoded = nil
                } else {
                    decoded = try PatchPackageCodec.decode(data, password: nil)
                }
                let item = PatchLibraryItem(
                    summary: summary,
                    project: decoded?.project,
                    contentKey: decoded?.contentKey,
                    packageURL: url
                )
                if summary.schemaVersion >= 2, let project = decoded?.project {
                    do {
                        _ = try PatchWorkspaceService.ensureWorkspace(for: project)
                    } catch {
                        log("patch: workspace unavailable for \(project.id.uuidString)")
                    }
                }
                byID[summary.packageID] = item
            } catch {
                log("patch: skipped invalid local package \(url.lastPathComponent)")
            }
        }
        let requestedBundledOrder = [
            "Aim Drag.3105",
            "Aim Lock.3105",
            "Cuello + Antena.3105",
            "Pecho + Antena.3105"
        ]
        return byID.values.sorted { lhs, rhs in
            let leftName = lhs.packageURL.lastPathComponent
            let rightName = rhs.packageURL.lastPathComponent
            let leftOrder = requestedBundledOrder.firstIndex(of: leftName)
            let rightOrder = requestedBundledOrder.firstIndex(of: rightName)
            if let leftOrder, let rightOrder { return leftOrder < rightOrder }
            if leftOrder != nil { return true }
            if rightOrder != nil { return false }
            return (lhs.project?.updatedAt ?? .distantPast) > (rhs.project?.updatedAt ?? .distantPast)
        }
    }


    /// Seeds built-in patch packages into the normal library on first launch.
    /// Each resource has its own installation marker so future app updates can
    /// add new bundled patches without re-importing packages users removed.
    private static func installBundledPackagesIfNeeded(fileManager: FileManager) {
        guard let root = try? packageRootURL(fileManager: fileManager) else { return }
        // Remove only the three previous built-in packages being replaced.
        // Other user-created/imported packages are left untouched.
        let replacedBundledNames = [
            "Cartier Pecho - Antena",
            "Cartier Cuello - Antena",
            "Cartier Drag"
        ]
        for oldName in replacedBundledNames {
            let oldURL = root.appendingPathComponent(oldName).appendingPathExtension("3105")
            if fileManager.fileExists(atPath: oldURL.path) {
                try? fileManager.removeItem(at: oldURL)
            }
            UserDefaults.standard.removeObject(forKey: "bundledPatchInstalled.\(oldName)")
        }

        let bundledNames = [
            "Aim Drag",
            "Aim Lock",
            "Cuello + Antena",
            "Pecho + Antena"
        ]
        for name in bundledNames {
            let marker = "bundledPatchInstalled.\(name)"
            guard !UserDefaults.standard.bool(forKey: marker),
                  let sourceURL = Bundle.main.url(
                    forResource: name,
                    withExtension: "3105",
                    subdirectory: "BundledPatches"
                  ) else { continue }
            let destinationURL = root.appendingPathComponent(name).appendingPathExtension("3105")
            do {
                if !fileManager.fileExists(atPath: destinationURL.path) {
                    let data = try Data(contentsOf: sourceURL, options: .mappedIfSafe)
                    // Validate the package envelope before making it part of the library.
                    _ = try PatchPackageCodec.inspect(data)
                    try data.write(to: destinationURL, options: [.atomic, .completeFileProtection])
                }
                UserDefaults.standard.set(true, forKey: marker)
            } catch {
                log("patch: bundled package install failed for \(name)")
            }
        }
    }

    static func readPackage(at url: URL) throws -> Data {
        let values = try url.resourceValues(forKeys: [.isDirectoryKey, .isRegularFileKey, .isSymbolicLinkKey])
        guard values.isDirectory != true,
              values.isSymbolicLink != true,
              values.isRegularFile == true else {
            throw PatchPackageError.invalidProject
        }
        return try Data(contentsOf: url, options: .mappedIfSafe)
    }

    static func save(
        data: Data,
        projectName: String,
        existingURL: URL? = nil,
        fileManager: FileManager = .default
    ) throws -> URL {
        let destination: URL
        if let existingURL {
            destination = existingURL
        } else {
            let root = try packageRootURL(fileManager: fileManager)
            let baseName = sanitizedFilename(projectName)
            var candidate = root.appendingPathComponent(baseName).appendingPathExtension("3105")
            var suffix = 2
            while fileManager.fileExists(atPath: candidate.path) {
                candidate = root.appendingPathComponent("\(baseName)-\(suffix)").appendingPathExtension("3105")
                suffix += 1
            }
            destination = candidate
        }
        try data.write(to: destination, options: [.atomic, .completeFileProtection])
        return destination
    }

    static func installImportedPackage(
        data: Data,
        decoded: DecodedPatchPackage,
        summary: PatchPackageSummary,
        existingURL: URL?,
        fileManager: FileManager = .default
    ) throws {
        let previousData = try existingURL.map { try readPackage(at: $0) }
        var savedURL: URL?
        do {
            savedURL = try save(
                data: data,
                projectName: decoded.project.name,
                existingURL: existingURL,
                fileManager: fileManager
            )
            if summary.schemaVersion >= 2 {
                _ = try PatchWorkspaceService.replaceWorkspace(
                    with: decoded.project,
                    fileManager: fileManager
                )
            } else {
                try? PatchWorkspaceService.deleteWorkspace(
                    projectID: decoded.project.id,
                    fileManager: fileManager
                )
            }
        } catch {
            if let previousData, let existingURL {
                try? previousData.write(
                    to: existingURL,
                    options: [.atomic, .completeFileProtection]
                )
            } else if let savedURL, fileManager.fileExists(atPath: savedURL.path) {
                try? fileManager.removeItem(at: savedURL)
            }
            throw error
        }
    }

    static func delete(_ item: PatchLibraryItem, fileManager: FileManager = .default) throws {
        if fileManager.fileExists(atPath: item.packageURL.path) {
            try fileManager.removeItem(at: item.packageURL)
        }
        try? PatchWorkspaceService.deleteWorkspace(projectID: item.id, fileManager: fileManager)
        try? PatchKeyStore.delete(for: item.summary)
    }

    static func synchronizeWorkspace(
        item: PatchLibraryItem,
        fileManager: FileManager = .default
    ) throws -> PatchProject {
        guard item.summary.schemaVersion >= 2,
              let baseProject = item.project,
              let contentKey = item.contentKey else {
            throw PatchPackageError.invalidProject
        }
        let workspace = try PatchWorkspaceService.ensureWorkspace(
            for: baseProject,
            fileManager: fileManager
        )
        let project = try PatchWorkspaceService.snapshot(
            baseProject: baseProject,
            workspaceURL: workspace,
            fileManager: fileManager
        )
        let original = try readPackage(at: item.packageURL)
        // Schema 9 exports carry fields that the current CARTIER editor does not
        // model. Keep their imported package byte-for-byte unchanged rather than
        // silently downgrading/re-encoding it as schema 2 during synchronization.
        if item.summary.schemaVersion != 9 {
            let updated = try PatchPackageCodec.update(
                original,
                project: project,
                contentKey: contentKey,
                schemaVersion: PatchPackageCodec.latestSchemaVersion
            )
            _ = try save(
                data: updated,
                projectName: project.name,
                existingURL: item.packageURL,
                fileManager: fileManager
            )
        }
        return project
    }

    private static func sanitizedFilename(_ rawName: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_ "))
        let scalars = rawName.unicodeScalars.map { allowed.contains($0) ? Character(String($0)) : "-" }
        let result = String(scalars)
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .prefix(80)
        return result.isEmpty ? "Patch" : String(result)
    }
}
