import Foundation

struct IOSBuildRelease: Identifiable {
    let version: String
    let builds: [String]
    let major: Int
    let minor: Int
    let patch: Int

    var id: String { version }

    /// The catalog can show newer releases without silently claiming support.
    var isSupported: Bool {
        builds.contains {
            ExploitSupportPolicy.isSupported(
                major: major,
                minor: minor,
                patch: patch,
                build: $0
            )
        }
    }
}

struct IOSBuildFamily: Identifiable {
    let major: Int
    let releases: [IOSBuildRelease]

    var id: Int { major }
}

/// Release names and build numbers transcribed from the supplied compatibility captures.
/// Unsupported releases remain visible as reference rows and are marked in Settings.
enum IOSBuildCatalog {
    static let families: [IOSBuildFamily] = [
        IOSBuildFamily(major: 17, releases: [
            IOSBuildRelease(version: "17.0", builds: ["21A329"], major: 17, minor: 0, patch: 0),
            IOSBuildRelease(version: "17.0.1", builds: ["21A340"], major: 17, minor: 0, patch: 1),
            IOSBuildRelease(version: "17.0.2", builds: ["21A350", "21A351"], major: 17, minor: 0, patch: 2),
            IOSBuildRelease(version: "17.0.3", builds: ["21A360"], major: 17, minor: 0, patch: 3),
            IOSBuildRelease(version: "17.1", builds: ["21B74", "21B80"], major: 17, minor: 1, patch: 0),
            IOSBuildRelease(version: "17.1.1", builds: ["21B91"], major: 17, minor: 1, patch: 1),
            IOSBuildRelease(version: "17.1.2", builds: ["21B101"], major: 17, minor: 1, patch: 2),
            IOSBuildRelease(version: "17.2", builds: ["21C62"], major: 17, minor: 2, patch: 0),
            IOSBuildRelease(version: "17.2.1", builds: ["21C66"], major: 17, minor: 2, patch: 1),
            IOSBuildRelease(version: "17.3", builds: ["21D50"], major: 17, minor: 3, patch: 0),
            IOSBuildRelease(version: "17.3.1", builds: ["21D61"], major: 17, minor: 3, patch: 1),
            IOSBuildRelease(version: "17.4", builds: ["21E219"], major: 17, minor: 4, patch: 0),
            IOSBuildRelease(version: "17.4.1", builds: ["21E236", "21E237"], major: 17, minor: 4, patch: 1),
            IOSBuildRelease(version: "17.5", builds: ["21F79"], major: 17, minor: 5, patch: 0),
            IOSBuildRelease(version: "17.5.1", builds: ["21F90"], major: 17, minor: 5, patch: 1),
            IOSBuildRelease(version: "17.6", builds: ["21G80"], major: 17, minor: 6, patch: 0),
            IOSBuildRelease(version: "17.6.1", builds: ["21G93", "21G101"], major: 17, minor: 6, patch: 1),
            IOSBuildRelease(version: "17.7", builds: ["21H16"], major: 17, minor: 7, patch: 0),
            IOSBuildRelease(version: "17.7.1", builds: ["21H216"], major: 17, minor: 7, patch: 1),
            IOSBuildRelease(version: "17.7.2", builds: ["21H221"], major: 17, minor: 7, patch: 2)
        ]),
        IOSBuildFamily(major: 18, releases: [
            IOSBuildRelease(version: "18.0", builds: ["22A3354"], major: 18, minor: 0, patch: 0),
            IOSBuildRelease(version: "18.0.1", builds: ["22A3370"], major: 18, minor: 0, patch: 1),
            IOSBuildRelease(version: "18.1", builds: ["22B83"], major: 18, minor: 1, patch: 0),
            IOSBuildRelease(version: "18.1.1", builds: ["22B91"], major: 18, minor: 1, patch: 1),
            IOSBuildRelease(version: "18.2", builds: ["22C152"], major: 18, minor: 2, patch: 0),
            IOSBuildRelease(version: "18.2.1", builds: ["22C161"], major: 18, minor: 2, patch: 1),
            IOSBuildRelease(version: "18.3", builds: ["22D63"], major: 18, minor: 3, patch: 0),
            IOSBuildRelease(version: "18.3.1", builds: ["22D72"], major: 18, minor: 3, patch: 1),
            IOSBuildRelease(version: "18.3.2", builds: ["22D82"], major: 18, minor: 3, patch: 2),
            IOSBuildRelease(version: "18.4", builds: ["22E240"], major: 18, minor: 4, patch: 0),
            IOSBuildRelease(version: "18.4.1", builds: ["22E252"], major: 18, minor: 4, patch: 1),
            IOSBuildRelease(version: "18.5", builds: ["22F76"], major: 18, minor: 5, patch: 0),
            IOSBuildRelease(version: "18.6", builds: ["22G86"], major: 18, minor: 6, patch: 0),
            IOSBuildRelease(version: "18.6.1", builds: ["22G90"], major: 18, minor: 6, patch: 1),
            IOSBuildRelease(version: "18.6.2", builds: ["22G100"], major: 18, minor: 6, patch: 2),
            IOSBuildRelease(version: "18.7", builds: ["22H20"], major: 18, minor: 7, patch: 0),
            IOSBuildRelease(version: "18.7.1", builds: ["22H31"], major: 18, minor: 7, patch: 1),
            IOSBuildRelease(version: "18.7.2", builds: ["22H124"], major: 18, minor: 7, patch: 2),
            IOSBuildRelease(version: "18.7.3", builds: ["22H217"], major: 18, minor: 7, patch: 3),
            IOSBuildRelease(version: "18.7.4", builds: ["22H218"], major: 18, minor: 7, patch: 4),
            IOSBuildRelease(version: "18.7.5", builds: ["22H311"], major: 18, minor: 7, patch: 5),
            IOSBuildRelease(version: "18.7.6", builds: ["22H320"], major: 18, minor: 7, patch: 6),
            IOSBuildRelease(version: "18.7.7", builds: ["22H333", "22H340"], major: 18, minor: 7, patch: 7),
            IOSBuildRelease(version: "18.7.8", builds: ["22H352"], major: 18, minor: 7, patch: 8),
            IOSBuildRelease(version: "18.7.9", builds: ["22H355"], major: 18, minor: 7, patch: 9),
            IOSBuildRelease(version: "18.7.10", builds: ["22H374"], major: 18, minor: 7, patch: 10)
        ]),
        IOSBuildFamily(major: 26, releases: [
            IOSBuildRelease(version: "26.0", builds: ["23A341", "23A345"], major: 26, minor: 0, patch: 0),
            IOSBuildRelease(version: "26.0.1", builds: ["23A355"], major: 26, minor: 0, patch: 1),
            IOSBuildRelease(version: "26.1", builds: ["23B85"], major: 26, minor: 1, patch: 0),
            IOSBuildRelease(version: "26.2", builds: ["23C55"], major: 26, minor: 2, patch: 0),
            IOSBuildRelease(version: "26.2.1", builds: ["23C71"], major: 26, minor: 2, patch: 1),
            IOSBuildRelease(version: "26.3", builds: ["23D127"], major: 26, minor: 3, patch: 0),
            IOSBuildRelease(version: "26.3.1", builds: ["23D8133"], major: 26, minor: 3, patch: 1),
            IOSBuildRelease(version: "26.4", builds: ["23E246"], major: 26, minor: 4, patch: 0),
            IOSBuildRelease(version: "26.4.1", builds: ["23E254"], major: 26, minor: 4, patch: 1),
            IOSBuildRelease(version: "26.4.2", builds: ["23E261"], major: 26, minor: 4, patch: 2),
            IOSBuildRelease(version: "26.5", builds: ["23F77"], major: 26, minor: 5, patch: 0),
            IOSBuildRelease(version: "26.5.1", builds: ["23F81"], major: 26, minor: 5, patch: 1),
            IOSBuildRelease(version: "26.5.2", builds: ["23F84"], major: 26, minor: 5, patch: 2),
            IOSBuildRelease(version: "26.6", builds: ["23G71"], major: 26, minor: 6, patch: 0),
            IOSBuildRelease(version: "26.6.1", builds: ["23G83"], major: 26, minor: 6, patch: 1),
            IOSBuildRelease(version: "26.6.2", builds: ["23G90"], major: 26, minor: 6, patch: 2),
            IOSBuildRelease(version: "26.7", builds: ["23H24"], major: 26, minor: 7, patch: 0)
        ]),
        IOSBuildFamily(major: 27, releases: [
            IOSBuildRelease(version: "27.0", builds: ["24A5355q", "24A5370h", "24A5380h", "24A5390f", "24A5408d", "24A5418b", "24A5424a", "24A5430a", "24A435", "24A437"], major: 27, minor: 0, patch: 0),
            IOSBuildRelease(version: "27.0.1", builds: ["24A446"], major: 27, minor: 0, patch: 1),
            IOSBuildRelease(version: "27.2", builds: ["24B5084k", "24B5089g", "24B119"], major: 27, minor: 2, patch: 0),
            IOSBuildRelease(version: "27.2.1", builds: ["24B156", "24B91034"], major: 27, minor: 2, patch: 1),
            IOSBuildRelease(version: "27.3", builds: ["24C5037i"], major: 27, minor: 3, patch: 0)
        ])
    ]
}

enum ExploitSupportPolicy {
    static let verifiedIOS17Range = "17.0–17.7.x"
    static let verifiedIOS18Range = "18.0–18.7.1"

    /// The iOS 18 release that closed the kernel exploit window.
    ///
    /// Apple fixed CVE-2025-43510 and CVE-2025-43520 — the bugs this project's
    /// kernel chain (DarkSword lineage) depends on — in iOS 18.7.2. Every
    /// later 18.x build is therefore unsupported by design, not by an
    /// oversight in the version table. Kept as a constant so the explanation
    /// shown to users cannot drift from the boundary enforced above.
    static let ios18KernelPatchedAt = "18.7.2"
    static let verifiedIOS26BadQueryRange = "26.0–26.6.1"
    static let verifiedIOS26WorseQueryRange = "26.7–26.7.2"

    /// Every 27.0–27.2 build is accepted unconditionally, so the range must
    /// stop at the minor version — writing "27.2.1" here would claim a patch
    /// boundary that `supportsWorseQuery` does not enforce.
    static let verifiedIOS27Range = "27.0–27.2"

    /// 27.3 is the only 27.x line that is build-gated, so it gets its own
    /// label. Rendering it inside `verifiedIOS27Range` would hide the fact
    /// that the boundary is a build number, not a version number.
    static let verifiedIOS27BuildGatedRange = "27.3 beta 1"

    static func supportsKernelExploit(
        major: Int,
        minor: Int,
        patch: Int,
        isA10: Bool = false
    ) -> Bool {
        guard minor >= 0, patch >= 0 else { return false }

        // A10 Fusion hangs inside the kernel chain on iOS 17. Refusing costs a
        // device that otherwise looks supported one capability; running it
        // costs a device-level hang that reboots the phone.
        if isA10 && major == 17 { return false }

        if major == 17 {
            return minor <= 7
        }

        if major == 18 {
            return minor < 7 || (minor == 7 && patch <= 1)
        }

        return false
    }

    /// bad_query still works on the builds it was verified for; it is kept as
    /// the primary backend there because it also reaches System Data.
    static func supportsBadQuery(major: Int, minor: Int, patch: Int) -> Bool {
        guard major == 26, minor >= 0, patch >= 0 else { return false }
        return minor < 6 || (minor == 6 && patch <= 1)
    }

    /// Builds where worse_query was verified working on 27.3.
    ///
    /// The upstream 3105 line gated every 27.x build through a table like this.
    /// 3106 replaced it with a bare `minor <= 3`, which let 27.3 beta 2 and
    /// later through even though Apple patched worse_query there — WQ Files
    /// reports the patch landing in 27.3 beta 2 (24C5049d) and recommends
    /// staying on beta 1 (24C5037i). A version range alone cannot express
    /// "this specific build was verified"; an unlisted build must be refused,
    /// otherwise the UI shows "activated" while every grant fails.
    static let verifiedIOS27Builds: [String] = [
        "24C5037i"   // iOS 27.3 beta 1 — operator-verified on hardware
    ]

    /// worse_query targets iOS 26.0–26.7.2 and 27.0–27.2 unconditionally.
    /// 27.3 is gated by `verifiedIOS27Builds` because the technique was
    /// patched mid-cycle.
    ///
    /// `build` defaults to an empty string on purpose: an empty build is not
    /// in the whitelist, so any call site that forgets to pass one fails
    /// closed on 27.3 instead of silently approving an unverified build.
    static func supportsWorseQuery(major: Int, minor: Int, patch: Int, build: String = "") -> Bool {
        guard minor >= 0, patch >= 0 else { return false }
        if major == 26 {
            return minor == 7 && patch <= 2
        }
        if major == 27 {
            if minor <= 2 {
                return true
            }
            if minor == 3 {
                // 27.3.0 only: beta 1 is a 27.3.0 build. Without the patch
                // check, a hypothetical 27.3.1 that reused a whitelisted
                // build string would slip through. Build numbers are unique
                // in practice, but the boundary should not depend on that.
                return patch == 0 && verifiedIOS27Builds.contains(build)
            }
        }
        return false
    }

    /// True for iOS 18 builds at or past the patch that closed the kernel
    /// exploit window (18.7.2+). Those are unsupported permanently, so the UI
    /// explains the reason instead of showing a bare "unsupported".
    static func isIOS18KernelPatched(major: Int, minor: Int, patch: Int) -> Bool {
        guard major == 18 else { return false }
        if minor > 7 { return true }
        return minor == 7 && patch >= 2
    }

    /// Every supported combination is enumerated explicitly by the three
    /// probes above. A fourth "experimental tier" used to short-circuit here
    /// but always returned false, which made it read as a live escape hatch
    /// while being dead code. Anything not listed is unsupported, full stop.
    /// Whether this launch needs the user to press Unlock before container
    /// access exists.
    ///
    /// Only the kernel backend qualifies. `bad_query` and `worse_query` obtain
    /// access from system APIs and are effectively always on, so a banner there
    /// would ask the user to confirm a step that does nothing. Pure so the rule
    /// can be tested without a device.
    static func requiresExplicitUnlock(isKernelBackend: Bool, hasAccess: Bool) -> Bool {
        isKernelBackend && !hasAccess
    }

    static func isSupported(
        major: Int,
        minor: Int,
        patch: Int,
        build: String,
        isA10: Bool = false
    ) -> Bool {
        if supportsKernelExploit(major: major, minor: minor, patch: patch, isA10: isA10) {
            return true
        }
        if supportsBadQuery(major: major, minor: minor, patch: patch) { return true }
        if supportsWorseQuery(major: major, minor: minor, patch: patch, build: build) { return true }
        return false
    }
}

/// Why a device is unsupported, as a localization key plus its arguments.
///
/// Pure on purpose: onboarding and `AppState.detectSupport()` both need this
/// explanation, and two hand-written copies would drift the moment one of the
/// version boundaries changes. Returns `nil` when the device *is* supported.
enum RejectionReason {
    struct Reason: Equatable {
        let key: String
        let arguments: [String]
    }

    static func make(
        major: Int,
        minor: Int,
        patch: Int,
        build: String,
        osVersion: String,
        isA10: Bool = false
    ) -> Reason? {
        let supported = ExploitSupportPolicy.isSupported(
            major: major, minor: minor, patch: patch, build: build, isA10: isA10
        )
        if supported { return nil }

        // A10 + iOS 17 is refused by chip, not by OS version. Without its own
        // branch the user would read "unsupported: iOS 17.7.9 (21H…)" — which
        // implies the OS is too new when the OS is in fact supported on every
        // other chip. The action is different too: stay put, don't update.
        if isA10 && major == 17 {
            return Reason(key: "status.unsupported_a10_ios17", arguments: [])
        }

        // iOS 18.7.2+ has a permanent, explainable cause: Apple patched the
        // kernel bugs this project depends on, so no future build of 3106 can
        // support them. A bare version string would leave the user with
        // nothing to act on.
        if ExploitSupportPolicy.isIOS18KernelPatched(major: major, minor: minor, patch: patch) {
            return Reason(key: "status.unsupported_ios18_patched",
                          arguments: [ExploitSupportPolicy.ios18KernelPatchedAt])
        }

        // 27.3 is build-gated: the technique was patched mid-cycle, so the
        // user needs to know which build to stay on.
        if major == 27 && minor == 3 {
            return Reason(key: "status.unsupported_ios27_build",
                          arguments: [ExploitSupportPolicy.verifiedIOS27Builds.joined(separator: ", ")])
        }

        return Reason(key: "status.unsupported_reason", arguments: [osVersion])
    }
}