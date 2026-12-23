var checks = 0
func check(_ condition: @autoclosure () -> Bool, _ label: String) {
    precondition(condition(), label)
    checks += 1
    print("OK: \(label)")
}
check(OnDevicePairingPolicy.canStart(major: 27, minor: 2, patch: 0), "iOS 27.2 puede iniciar el flujo de emparejamiento")
check(OnDevicePairingPolicy.canStart(major: 27, minor: 0, patch: 1), "iOS 27.0.1 puede iniciar el flujo")
check(!OnDevicePairingPolicy.canStart(major: 26, minor: 6, patch: 1), "iOS anterior no simula emparejamiento en el dispositivo")
check(!OnDevicePairingPolicy.canStart(major: 27, minor: -1, patch: 0), "Una versión malformada no puede iniciar")
check(ExploitSupportPolicy.isSupported(major: 27, minor: 2, patch: 0, build: ""), "Se conserva el soporte iOS 27.2 que ya tenía la segunda base")
check(OnDevicePairingPolicy.normalizedIPv4("10.7.0.1") == "10.7.0.1", "Se conserva la dirección de LocalDevVPN")
check(OnDevicePairingPolicy.normalizedIPv4(" 10.7.0.1/32\n") == "10.7.0.1", "Se acepta la dirección CIDR mostrada por LocalDevVPN")
check(OnDevicePairingPolicy.normalizedIPv4("10.7.0.2/24") == "10.7.0.2", "No se fuerza una dirección distinta a la elegida")
check(OnDevicePairingPolicy.normalizedIPv4("999.7.0.1") == nil, "No se permiten octetos fuera de rango")
check(OnDevicePairingPolicy.normalizedIPv4("10.7.0") == nil, "No se permiten direcciones incompletas")
check(OnDevicePairingPolicy.normalizedIPv4("10.7.0.1/33") == nil, "No se permite un prefijo CIDR fuera de rango")
check(OnDevicePairingPolicy.normalizedIPv4("https://10.7.0.1") == nil, "No se permiten URLs como dirección del túnel")
check(OnDevicePairingPolicy.normalizedIPv4("") == nil, "Una dirección vacía no inicia conexiones")
check(OnDevicePairingPolicy.normalizedIPv4("10.7.0.1/32/4") == nil, "No se permiten varios prefijos")
check(OnDevicePairingPolicy.normalizedIPv4("10.7. 0.1") == nil, "No se permiten espacios dentro de la dirección")
print("\(checks) pruebas de emparejamiento aprobadas")
