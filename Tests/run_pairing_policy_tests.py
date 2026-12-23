"""Exercise the actual native pairing rules using Swift 5.10+, without iOS frameworks."""
from pathlib import Path
import subprocess
import tempfile
root = Path(__file__).resolve().parents[1]
policy = (root / 'ThreeOneOSSix/helpers/PairingPolicy.swift').read_text()
support = (root / 'ThreeOneOSSix/helpers/SupportPolicy.swift').read_text().replace('import Foundation', '')
tests = (root / 'tests/pairing_policy_tests.swift').read_text()
with tempfile.TemporaryDirectory() as folder:
    main = Path(folder) / 'main.swift'
    main.write_text(policy + '\n' + support + '\n' + tests)
    binary = Path(folder) / 'pairing-tests'
    subprocess.run(['swiftc', str(main), '-o', str(binary)], check=True)
    subprocess.run([str(binary)], check=True)
