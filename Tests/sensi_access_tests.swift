let modernUDID = "00008110-001234567890ABCD"
let legacyUDID = "0123456789abcdef0123456789abcdef01234567"
precondition(!SensiAccessPolicy.canSubmit(key: "", udid: modernUDID), "Key is required")
precondition(!SensiAccessPolicy.canSubmit(key: "  \n", udid: modernUDID), "Blank key must fail")
precondition(!SensiAccessPolicy.canSubmit(key: "test-license", udid: ""), "UDID is required")
precondition(!SensiAccessPolicy.canSubmit(key: "test-license", udid: "not-a-udid"), "Invalid UDID must fail")
precondition(SensiAccessPolicy.canSubmit(key: "test-license", udid: modernUDID), "Modern UDID must pass")
precondition(SensiAccessPolicy.canSubmit(key: "test-license", udid: legacyUDID), "Legacy UDID must pass")
precondition(!SensiAccessPolicy.validUDID("00008110-001234567890ABCG"), "Non-hexadecimal characters must fail")
precondition(!SensiAccessPolicy.validUDID(modernUDID + "0"), "Wrong length must fail")
precondition(SensiAccessPolicy.normalizeUDID(" \n00008110-001234567890abcd\n") == modernUDID, "Normalize pasted UDID")
print("SENSI access: 9 checks passed")
