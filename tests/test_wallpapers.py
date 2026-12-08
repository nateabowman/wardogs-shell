import hashlib
import io
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import wallpapers


class GalleryTests(unittest.TestCase):
    def test_installed_copy_can_supply_an_offline_upgrade(self):
        data = b"verified artwork"
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            (root / "sample.jpg").write_bytes(data)
            with patch.object(wallpapers, "ASSETS", root / "checkout"), patch.object(wallpapers, "urlopen") as download:
                self.assertEqual(wallpapers.fetch("sample.jpg", hashlib.sha256(data).hexdigest(), "https://example.org/picture", root), data)
                download.assert_not_called()

    def test_unexpected_publisher_response_is_rejected(self):
        with patch.object(wallpapers, "urlopen", return_value=io.BytesIO(b"changed bytes")):
            with self.assertRaisesRegex(ValueError, "Publisher image changed"):
                wallpapers.fetch("unlisted.jpg", "0" * 64, "https://example.org/picture")
