import importlib.util
import unittest
from pathlib import Path
SCRIPT = Path(__file__).parents[1] / 'bin' / 'ingest-inbox.py'
spec = importlib.util.spec_from_file_location('ingest_inbox', SCRIPT)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
class IngestTests(unittest.TestCase):
    def test_stable_id(self): self.assertEqual(module.stable_id('notes/a.md'), module.stable_id('notes/a.md'))
    def test_ids_differ_by_path(self): self.assertNotEqual(module.stable_id('a.md'), module.stable_id('b.md'))
    def test_supported_extensions(self): self.assertIn('.md', module.SUPPORTED); self.assertNotIn('.pdf', module.SUPPORTED)
if __name__ == '__main__': unittest.main()