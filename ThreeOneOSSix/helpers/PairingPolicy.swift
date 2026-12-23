// Availability of the pairing workflow is not verification of exploit support.
enum OnDevicePairingPolicy {
    static func canStart(major: Int, minor: Int, patch: Int) -> Bool {
        major >= 27 && minor >= 0 && patch >= 0
    }

    static func normalizedIPv4(_ input: String) -> String? {
        let address = String(input.drop(while: { $0.isWhitespace }).reversed().drop(while: { $0.isWhitespace }).reversed())
        let cidr = address.split(separator: "/", omittingEmptySubsequences: false)
        guard cidr.count == 1 || (cidr.count == 2 && Int(cidr[1]).map { (0...32).contains($0) } == true) else { return nil }
        let parts = cidr[0].split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 4 else { return nil }
        var values: [String] = []
        for part in parts {
            guard !part.isEmpty, part.allSatisfy({ $0.isASCII && $0.isNumber }),
                  let value = Int(part), (0...255).contains(value) else { return nil }
            values.append(String(value))
        }
        return values.joined(separator: ".")
    }
}
