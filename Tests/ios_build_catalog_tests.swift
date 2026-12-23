var failures = 0

func expect(_ condition: Bool, _ message: String) {
    if !condition {
        failures += 1
        print("FAIL: \(message)")
    }
}

expect(IOSBuildCatalog.families.map(\.major) == [17, 18, 26, 27], "all four supplied iOS families")
expect(IOSBuildCatalog.families.flatMap(\.releases).count == 68, "all supplied release rows")

let releases = IOSBuildCatalog.families.flatMap(\.releases)
expect(Set(releases.map(\.id)).count == releases.count, "release IDs are unique")
expect(releases.allSatisfy { !$0.builds.isEmpty }, "every release names at least one build")

func release(_ version: String) -> IOSBuildRelease? {
    releases.first { $0.version == version }
}

expect(release("17.7.2")?.builds == ["21H221"], "latest supplied iOS 17 build")
expect(release("18.7.1")?.isSupported == true, "iOS 18.7.1 remains supported")
expect(release("18.7.2")?.isSupported == false, "iOS 18.7.2 is reference-only")
expect(release("18.7.10")?.isSupported == false, "iOS 18.7.10 is reference-only")
expect(release("26.6.2")?.isSupported == false, "iOS 26.6.2 is reference-only")
expect(release("26.7")?.isSupported == true, "iOS 26.7 remains supported")
expect(release("27.3")?.isSupported == true, "the supplied 27.3 beta build remains supported")

if failures > 0 {
    fatalError("iOS build catalog: \(failures) failure(s)")
}
print("iOS build catalog: 11 checks passed")
