"""Compile and exercise the exact production formatter; needs Swift, not the iOS SDK."""
from pathlib import Path
import subprocess
import tempfile
root = Path(__file__).resolve().parents[1]
source = (root / 'ThreeOneOSSix/helpers/MusicSession.swift').read_text()
formatter = source.split('// MARK: - License time presentation (Foundation-only)\n', 1)[1].split('// MARK: - End license time presentation', 1)[0]
with tempfile.TemporaryDirectory() as folder:
    main = Path(folder) / 'main.swift'
    main.write_text('import Foundation\n' + formatter + '\n' + (root / 'tests/license_time_tests.swift').read_text())
    binary = Path(folder) / 'license-time-tests'
    subprocess.run(['swiftc', str(main), '-o', str(binary)], check=True)
    subprocess.run([str(binary)], check=True)
