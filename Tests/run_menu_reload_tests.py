"""Exercise the exact production reload()/refresh() with injected catalog/receipt dependencies.
No SwiftUI/iOS SDK needed. Requires swiftc on PATH; no duplicate reload implementation.
"""
from pathlib import Path
import subprocess
import tempfile
root = Path(__file__).resolve().parents[1]
source = (root / 'ThreeOneOSSix/helpers/ROJ4MenuCatalog.swift').read_text()
methods = source.split('    @discardableResult\n    func reload()', 1)[1].split('    func toggle(', 1)[0]
methods = '    @discardableResult\n    func reload()' + methods
fixture = r'''
typealias UUID = Int
struct ROJ4MenuEntry { let id: UUID }
enum TestError: Error { case injected }
extension Error { var localizedDescription: String { "Fallo simulado" } }
enum ROJ4MenuCatalog {
    static var next = [ROJ4MenuEntry(id: 1), ROJ4MenuEntry(id: 2)]
    static var failRead = false
    static var corruptID: UUID?
    static var verified: [UUID] = []
    static func entries() throws -> [ROJ4MenuEntry] {
        if failRead { throw TestError.injected }
        return next
    }
    static func project(for entry: ROJ4MenuEntry) throws -> Int {
        if entry.id == corruptID { throw TestError.injected }
        verified.append(entry.id)
        return entry.id
    }
}
enum DevicePatchService {
    static var applied: Set<UUID> = [2]
    static func latestReceipt(projectID: UUID) -> Int? { applied.contains(projectID) ? projectID : nil }
}
final class StoreFixture {
    var entries: [ROJ4MenuEntry] = []
    var activeIDs: Set<UUID> = []
    var busyID: UUID?
    var errorMessage: String?
'''
checks = r'''
}
let store = StoreFixture()
precondition(store.reload())
precondition(store.entries.map(\.id) == [1, 2])
precondition(ROJ4MenuCatalog.verified == [1, 2])
precondition(store.activeIDs == [2])
print("OK: Actualizar recarga y verifica todos los parches y sus estados")
ROJ4MenuCatalog.failRead = true
precondition(!store.reload())
precondition(store.errorMessage != nil && store.entries.map(\.id) == [1, 2])
print("OK: Error al leer conserva el último catálogo válido y avisa")
ROJ4MenuCatalog.failRead = false
ROJ4MenuCatalog.next = [ROJ4MenuEntry(id: 3), ROJ4MenuEntry(id: 4)]
ROJ4MenuCatalog.corruptID = 4
precondition(!store.reload())
precondition(store.entries.map(\.id) == [1, 2])
print("OK: Paquete dañado no publica un catálogo parcial")
ROJ4MenuCatalog.corruptID = nil
precondition(store.reload() && store.errorMessage == nil)
precondition(store.entries.map(\.id) == [3, 4])
print("OK: Reintentar tras el error recupera el catálogo y limpia el error")
store.busyID = 3
ROJ4MenuCatalog.next = []
precondition(!store.reload() && store.entries.map(\.id) == [3, 4])
print("OK: Actualizar no interrumpe una operación en curso")
precondition(DevicePatchService.applied == [2])
print("OK: Actualizar no aplica ni desactiva parches")
'''.replace('\\.id', r'\.id')
with tempfile.TemporaryDirectory() as folder:
    main = Path(folder) / 'main.swift'
    main.write_text(fixture + methods + checks)
    binary = Path(folder) / 'reload-tests'
    subprocess.run(['swiftc', str(main), '-o', str(binary)], check=True)
    subprocess.run([str(binary)], check=True)
