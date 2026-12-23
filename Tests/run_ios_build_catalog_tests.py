"""Compile and run the real Foundation-only iOS build catalog and support policy."""
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
policy = (ROOT / "ThreeOneOSSix/helpers/SupportPolicy.swift").read_text().replace("import Foundation\n", "", 1)
tests = (ROOT / "tests/ios_build_catalog_tests.swift").read_text()
with tempfile.TemporaryDirectory() as folder:
    main = Path(folder) / "main.swift"
    main.write_text(policy + "\n" + tests)
    binary = Path(folder) / "ios-build-catalog-tests"
    subprocess.run(["swiftc", str(main), "-o", str(binary)], check=True)
    subprocess.run([str(binary)], check=True)
