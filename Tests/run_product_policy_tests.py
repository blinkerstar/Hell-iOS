"""Run the actual pure Swift product policy, without needing SwiftUI or iOS.
Requires Swift 5.10+ on PATH. No duplicate Python implementation of the rules.
"""
from pathlib import Path
import subprocess
import tempfile
root = Path(__file__).resolve().parents[1]
source = (root / 'ThreeOneOSSix/helpers/ROJ4MenuCatalog.swift').read_text()
policy = source.split('// MARK: - Music product configuration (Foundation-only, tested on Linux)\n', 1)[1].split('// MARK: - End Foundation-only product policy', 1)[0]
tests = (root / 'tests/product_policy_tests.swift').read_text()
with tempfile.TemporaryDirectory() as folder:
    main = Path(folder) / 'main.swift'
    main.write_text(policy + '\n' + tests)
    binary = Path(folder) / 'product-tests'
    subprocess.run(['swiftc', str(main), '-o', str(binary)], check=True)
    subprocess.run([str(binary)], check=True)
