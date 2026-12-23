"""Run the actual Foundation-only Swift access policy, no iOS SDK required."""
from pathlib import Path
import subprocess, tempfile
root = Path(__file__).resolve().parents[1]
source = (root / 'ThreeOneOSSix/helpers/MusicSession.swift').read_text()
policy = source.split('// MARK: - SENSI access policy (Foundation-only)\n', 1)[1].split('// MARK: - End SENSI access policy', 1)[0]
tests = (root / 'tests/sensi_access_tests.swift').read_text()
with tempfile.TemporaryDirectory() as folder:
    main = Path(folder) / 'main.swift'
    main.write_text('import Foundation\n' + policy + '\n' + tests)
    binary = Path(folder) / 'sensi-access-tests'
    subprocess.run(['swiftc', str(main), '-o', str(binary)], check=True)
    subprocess.run([str(binary)], check=True)
