import zipfile
from pathlib import Path

import build_packages

ROOT = Path(__file__).resolve().parents[2]


def test_zip_holds_the_add_on_and_licence(tmp_path: Path) -> None:
    with zipfile.ZipFile(build_packages.build(ROOT, tmp_path)) as archive:
        assert sorted(archive.namelist()) == [
            "KeyCarry/KeyCarry.lua",
            "KeyCarry/KeyCarry.txt",
            "KeyCarry/LICENSE",
            "KeyCarry/Layout.lua",
        ]
