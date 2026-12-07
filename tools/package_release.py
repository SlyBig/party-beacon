"""Build a Party Beacon install ZIP from a version tag."""

import argparse
import io
from pathlib import Path
import re
import subprocess
import zipfile


ROOT = Path(__file__).resolve().parents[1]
ADDON = "PartyBeacon"
TOC = f"{ADDON}/{ADDON}.toc"


def package(tag: str, output_dir: Path) -> Path:
    if not re.fullmatch(r"v\d+\.\d+\.\d+", tag):
        raise ValueError("Expected a version tag such as v0.2.0")

    archive = subprocess.check_output(
        ["git", "archive", "--format=zip", f"refs/tags/{tag}", "--", ADDON],
        cwd=ROOT,
    )
    with zipfile.ZipFile(io.BytesIO(archive)) as release:
        toc = release.read(TOC).decode("utf-8")
        if f"## Version: {tag[1:]}" not in toc.splitlines():
            raise ValueError(f"{tag} does not match the version in {TOC}")
        for entry in toc.splitlines():
            if entry.strip() and not entry.startswith("#"):
                release.getinfo(f"{ADDON}/{entry.strip()}")
        invalid = release.testzip()
        if invalid:
            raise ValueError(f"Invalid archive entry: {invalid}")

    output_dir.mkdir(parents=True, exist_ok=True)
    destination = output_dir / f"{ADDON}-{tag[1:]}.zip"
    destination.write_bytes(archive)
    return destination


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tag", help="Git tag, for example v0.2.0")
    parser.add_argument("--output-dir", type=Path, default=Path.cwd())
    args = parser.parse_args()
    print(package(args.tag, args.output_dir))
