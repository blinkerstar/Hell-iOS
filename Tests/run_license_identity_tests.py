"""Decode the production activation response without an iOS SDK."""
from pathlib import Path
import subprocess, tempfile
root = Path(__file__).resolve().parents[1]
source = (root / 'ThreeOneOSSix/helpers/MusicSession.swift').read_text()
response = source.split('private struct PantherActivationResponse: Decodable {', 1)[1].split('private struct PantherPatchResponse:', 1)[0]
checks = r'''
private func activation(_ fields: String) throws -> PantherActivationResponse {
    try JSONDecoder().decode(PantherActivationResponse.self, from: Data(("{\"ok\":true,\"role\":\"user\",\"menus\":[\"patches\"],\"permanent\":true" + fields + "}").utf8))
}
private let named = try activation(",\"user_name\":\"Alexa Sánchez\"")
precondition(named.displayName == "Alexa Sánchez")
print("OK: Intel utiliza el nombre devuelto por el servidor, sin reemplazarlo por la marca")
private let unnamed = try activation("")
precondition(unnamed.displayName == nil)
print("OK: Si el servidor no envía nombre no se inventa una identidad")
private let blank = try activation(",\"license_name\":\"   \"")
precondition(blank.displayName == nil)
print("OK: Un nombre vacío no se presenta como identidad verificada")
'''
with tempfile.TemporaryDirectory() as folder:
    main=Path(folder)/'main.swift'
    main.write_text('import Foundation\nprivate struct PantherActivationResponse: Decodable {'+response+'\n'+checks)
    binary=Path(folder)/'identity-tests'
    subprocess.run(['swiftc',str(main),'-o',str(binary)],check=True)
    subprocess.run([str(binary)],check=True)
