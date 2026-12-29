"""Restore exact V27-Pilot R3 project, offline."""
import hashlib
from pathlib import Path, PurePosixPath
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parent
DEST = ROOT / "restored"
ZIP = ROOT / "Canardi_V27_Pilot_Godot.zip"
EXPECTED_SHA256 = "8c720ffaf9d259e745822dc6b20c3319930cc6a0bd9c12785d7a5ec7cf6b9548"

def main():
    if DEST.exists() or ZIP.exists():
        raise SystemExit("Output exists; move or rename it before restoring again.")
    parts = [ROOT / "archive" / f"part-{i:03}.bin" for i in range(151)]
    if not all(p.is_file() for p in parts):
        raise SystemExit("Archive parts missing. Clone or download the complete repository.")
    digest = hashlib.sha256()
    with ZIP.open("xb") as out:
        for p in parts:
            with p.open("rb") as src:
                while block := src.read(1024 * 1024):
                    digest.update(block)
                    out.write(block)
    if ZIP.stat().st_size != 105062911 or digest.hexdigest() != EXPECTED_SHA256:
        raise SystemExit("Archive hash mismatch. No source was extracted.")
    with ZipFile(ZIP) as z:
        entries = z.infolist()
        if len(entries) != 4458 or z.testzip() is not None:
            raise SystemExit("Archive integrity check failed.")
        for entry in entries:
            p = PurePosixPath(entry.filename)
            if p.is_absolute() or ".." in p.parts or chr(92) in entry.filename or not p.parts or p.parts[0] != "game20":
                raise SystemExit("Unexpected archive path; extraction stopped.")
            if (entry.external_attr >> 16) & 0o170000 == 0o120000:
                raise SystemExit("Unexpected symbolic link.")
        DEST.mkdir()
        z.extractall(DEST)
    print("SHA-256 verified:", EXPECTED_SHA256)
    print("Godot project:", DEST / "game20/project.godot")
if __name__ == "__main__":
    main()
