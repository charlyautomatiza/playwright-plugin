import json
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
VERIFIER = ROOT / "scripts" / "verify_evals.py"


class VerifyEvalsTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        shutil.copytree(ROOT / "skills", self.root / "skills")
        self.manifest = self.root / "skills" / "a11y-sentinel" / "evals" / "evals.json"

    def run_verifier(self):
        return subprocess.run(
            [sys.executable, str(VERIFIER), "--root", str(self.root)],
            text=True, capture_output=True, check=False,
        )

    def write_manifest(self, data):
        self.manifest.write_text(json.dumps(data), encoding="utf-8")

    def test_valid_manifests(self):
        result = self.run_verifier()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("5 manifests, 10 unique planned cases", result.stdout)

    def test_duplicate_id_fails(self):
        data = json.loads(self.manifest.read_text(encoding="utf-8"))
        data["evals"][1]["id"] = data["evals"][0]["id"]
        self.write_manifest(data)
        result = self.run_verifier()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("duplicate id", result.stderr)

    def test_missing_reference_fails(self):
        data = json.loads(self.manifest.read_text(encoding="utf-8"))
        data["evals"][0]["files"].append("references/missing.md")
        self.write_manifest(data)
        result = self.run_verifier()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("missing or nonlocal skill file", result.stderr)

    def test_missing_permission_fails(self):
        data = json.loads(self.manifest.read_text(encoding="utf-8"))
        del data["evals"][0]["permissions"]["forbidden"]
        self.write_manifest(data)
        result = self.run_verifier()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("permissions.forbidden", result.stderr)


if __name__ == "__main__":
    unittest.main()
