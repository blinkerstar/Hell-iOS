// Appended by run_product_policy_tests.py to the exact production policy block.
var testsRun = 0
func check(_ name: String, _ body: () throws -> Bool) throws {
    let passed = try body()
    precondition(passed, name)
    testsRun += 1
    print("OK: \(name)")
}
func rejected(_ configuration: AppleTVProductConfiguration) -> Bool {
    do { try configuration.validate(); return false } catch { return true }
}
try check("No guardar una configuración vacía") {
    rejected(AppleTVProductConfiguration(aimbotCode: nil, hologramCode: nil))
}
try check("HEAD es una selección válida") {
    try AppleTVProductConfiguration(aimbotCode: "HEAD", hologramCode: nil).validate(); return true
}
try check("NECK es una selección válida") {
    try AppleTVProductConfiguration(aimbotCode: "NECK", hologramCode: nil).validate(); return true
}
try check("CHEST usa el nuevo código CHEST") {
    try AppleTVProductConfiguration(aimbotCode: "CHEST", hologramCode: nil).validate(); return true
}
try check("Guardar el parche y holograma elegidos, sin sustituir sus códigos") {
    let configuration = AppleTVProductConfiguration(aimbotCode: "NECK", hologramCode: "HOLO_ARMA_AZUL")
    try configuration.validate()
    return configuration.codes == ["NECK", "HOLO_ARMA_AZUL"]
}
try check("El único holograma permitido es HOLO_ARMA_AZUL") {
    AppleTVProductConfiguration.hologramCodes == ["HOLO_ARMA_AZUL"]
}
try check("Los cuatro hologramas VIP anteriores ya no se pueden elegir") {
    ["VIP1", "VIP2", "VIP3", "VIP4"].allSatisfy {
        rejected(AppleTVProductConfiguration(aimbotCode: nil, hologramCode: $0))
    }
}
try check("El código anterior BODY ya no se puede elegir") {
    rejected(AppleTVProductConfiguration(aimbotCode: "BODY", hologramCode: nil))
}
try check("No aceptar un holograma en el campo del parche") {
    rejected(AppleTVProductConfiguration(aimbotCode: "HOLO_ARMA_AZUL", hologramCode: nil))
}
try check("No aceptar un parche en el campo del holograma") {
    rejected(AppleTVProductConfiguration(aimbotCode: nil, hologramCode: "HEAD"))
}
try check("No aceptar códigos desconocidos") {
    rejected(AppleTVProductConfiguration(aimbotCode: "UNKNOWN", hologramCode: "VIP5"))
}
try check("ACTIVAR PRODUCTO no desactiva una selección que ya está aplicada") {
    let configuration = AppleTVProductConfiguration(aimbotCode: "HEAD", hologramCode: "HOLO_ARMA_AZUL")
    return try configuration.codesToActivate(activeCodes: ["HEAD", "HOLO_ARMA_AZUL"]).isEmpty
}
try check("ACTIVAR PRODUCTO aplica solo lo que falta") {
    let configuration = AppleTVProductConfiguration(aimbotCode: "HEAD", hologramCode: "HOLO_ARMA_AZUL")
    return try configuration.codesToActivate(activeCodes: ["HEAD"]) == ["HOLO_ARMA_AZUL"]
}
try check("Sin holograma restaura el holograma activo") {
    let configuration = AppleTVProductConfiguration(aimbotCode: "HEAD", hologramCode: nil)
    return try configuration.codesToRestore(activeCodes: ["HEAD", "HOLO_ARMA_AZUL"]) == ["HOLO_ARMA_AZUL"]
}
try check("Sin parche restaura el parche activo") {
    let configuration = AppleTVProductConfiguration(aimbotCode: nil, hologramCode: "HOLO_ARMA_AZUL")
    return try configuration.codesToRestore(activeCodes: ["NECK", "HOLO_ARMA_AZUL"]) == ["NECK"]
}
try check("Cambiar de parche conserva la transacción existente para sus alternativas") {
    let configuration = AppleTVProductConfiguration(aimbotCode: "CHEST", hologramCode: "HOLO_ARMA_AZUL")
    return try configuration.codesToRestore(activeCodes: ["NECK", "HOLO_ARMA_AZUL"]).isEmpty
}
try check("DRAG es seleccionable") {
    try AppleTVProductConfiguration(aimbotCode: "DRAG", hologramCode: nil).validate(); return true
}
try check("BALAS MEGICA es seleccionable") {
    try AppleTVProductConfiguration(aimbotCode: "BALAS_MAGICAS", hologramCode: nil).validate(); return true
}
try check("Los cinco parches suministrados son seleccionables") {
    Set<String>(["HEAD", "NECK", "CHEST", "DRAG", "BALAS_MAGICAS"]).isSubset(of: AppleTVProductConfiguration.aimbotCodes) && AppleTVProductConfiguration.aimbotCodes.contains("HS_LOW_ANTENA")
}
try check("Un DRAG o BALAS MÁGICAS que quedó aplicado se restaura al guardar sin parche") {
    let configuration = AppleTVProductConfiguration(aimbotCode: nil, hologramCode: "HOLO_ARMA_AZUL")
    return try configuration.codesToRestore(activeCodes: ["DRAG", "BALAS_MAGICAS", "HOLO_ARMA_AZUL"]) == ["DRAG", "BALAS_MAGICAS"]
}
try check("Un interruptor de apuntado reemplaza la selección anterior sin combinar parches") {
    let configuration = AppleTVProductConfiguration(aimbotCode: "HEAD", hologramCode: "HOLO_ARMA_AZUL")
    return configuration.settingAim("NECK", enabled: true).codes == ["NECK", "HOLO_ARMA_AZUL"]
}
try check("Apagar un parche conserva el holograma activo") {
    let configuration = AppleTVProductConfiguration(aimbotCode: "HEAD", hologramCode: "HOLO_ARMA_AZUL")
    return configuration.settingAim("HEAD", enabled: false).codes == ["HOLO_ARMA_AZUL"]
}
try check("Apagar el holograma conserva el parche activo") {
    let configuration = AppleTVProductConfiguration(aimbotCode: "HEAD", hologramCode: "HOLO_ARMA_AZUL")
    return configuration.settingHologram("HOLO_ARMA_AZUL", enabled: false).codes == ["HEAD"]
}
try check("Encender el holograma conserva el parche activo") {
    let configuration = AppleTVProductConfiguration(aimbotCode: "HEAD", hologramCode: nil)
    return configuration.settingHologram("HOLO_ARMA_AZUL", enabled: true).codes == ["HEAD", "HOLO_ARMA_AZUL"]
}
try check("Apagar el último interruptor da una selección vacía para restaurar todos") {
    let configuration = AppleTVProductConfiguration(aimbotCode: "HEAD", hologramCode: nil)
    return configuration.settingAim("HEAD", enabled: false).codes.isEmpty
}
try check("Apagar una opción ya inactiva no borra el parche elegido") {
    let configuration = AppleTVProductConfiguration(aimbotCode: "NECK", hologramCode: nil)
    return configuration.settingAim("HEAD", enabled: false).codes == ["NECK"]
}
print("\(testsRun) pruebas de reglas aprobadas")
