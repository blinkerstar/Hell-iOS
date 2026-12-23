let now = Date(timeIntervalSince1970: 1_800_000_000)
func expectTime(_ interval: TimeInterval?, permanent: Bool = false, _ expected: String) {
    let expiry = interval.map { now.addingTimeInterval($0) }
    let actual = SensiLicenseTime.display(expiresAt: expiry, permanent: permanent, now: now)
    precondition(actual == expected, "Esperado: \(expected); obtenido: \(actual)")
}
expectTime(85_996, "0d 23h 53m 16s")
expectTime(90_061, "1d 1h 1m 1s")
expectTime(60, "0d 0h 1m 0s")
expectTime(1, "0d 0h 0m 1s")
expectTime(0.25, "0d 0h 0m 1s")
expectTime(0, "0d 0h 0m 0s")
expectTime(-100, "0d 0h 0m 0s")
expectTime(nil, "No disponible")
expectTime(nil, permanent: true, "Permanente")
expectTime(-1, permanent: true, "Permanente")
let expiry = now.addingTimeInterval(10)
precondition(SensiLicenseTime.display(expiresAt: expiry, permanent: false, now: now.addingTimeInterval(1)) == "0d 0h 0m 9s")
print("11 pruebas del tiempo restante aprobadas")
