from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

class Releases(unittest.TestCase):
    def test_version_integrity(self):
        self.assertTrue(Path("sync.py").exists(), "No release importer yet")
        from sync import update
        with TemporaryDirectory() as d:
            file=Path(d)/"pulse.rb"
            def release(v):
                return {"tag_name": "v"+v, "draft":False, "prerelease":False,
                        "assets":[{"name":f"pulse-{v}-{arch}.tar.gz","digest":"sha256:"+sha*64}
                                  for arch,sha in (("macos-arm64","a"),("linux-x86_64","b"))]}
            first=release("0.2.1")
            self.assertTrue(update(first,file))
            text=file.read_text()
            self.assertIn('a'*64,text)
            self.assertIn('b'*64,text)
            self.assertNotIn("@VERSION@",text)
            self.assertFalse(update(first,file))
            for bad in (dict(first,assets=first["assets"][:1]),dict(first,draft=True),
                        dict(first,prerelease=True),dict(first,tag_name='v1.2.3";exit'),
                        release("0.1.9")):
                with self.assertRaises(ValueError):
                    update(bad,file)
                self.assertEqual(text,file.read_text())
            first["assets"][0]["digest"]="sha256:"+"c"*64
            with self.assertRaises(ValueError):
                update(first,file)
            self.assertTrue(update(release("0.10.0"),file))
            self.assertIn('version "0.10.0"',file.read_text())

if __name__=="__main__":
    unittest.main()
