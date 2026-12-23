"""Builds the zips.

  python tools/package.py source OUT.zip     the project itself
  python tools/package.py windows OUT.zip    ready to run on Windows, with Python inside
"""
import io
import subprocess
import sys
import tempfile
import urllib.request
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PYTHON = "3.13.17"
SKIP = {"my-files", "__pycache__", ".pytest_cache", "dist"}
START = """@echo off
title {title}
set PYTHONUTF8=1
cd /d "%~dp0"
if not exist "runtime\\python.exe" (
  echo Please unzip the whole Votive folder first, then start it from there.
  pause
  exit /b
)
"runtime\\python.exe" {script}
echo.
{end}pause
"""
STARTERS = {"Start Votive.bat": dict(title="Votive", script="bot.py", end="echo Votive has stopped.\n"),
            "Check My Art.bat": dict(title="Votive art", script="check_art.py", end="")}


def files(only=None):
    for path in sorted(ROOT.rglob("*")):
        rel = path.relative_to(ROOT)
        if path.is_file() and not SKIP & set(rel.parts) and (only is None or rel.parts[0] in only):
            yield path, rel.as_posix()


def windows(out: zipfile.ZipFile):
    only = {"votive", "data", "assets", "bot.py", "check_art.py", "SETUP.txt", "CHANGELOG.md", "CREDITS.md"}
    for path, rel in files(only):
        if path.suffix in (".txt", ".md"):  # Notepad line endings
            out.writestr(f"Votive/{rel}", path.read_text(encoding="utf-8").replace("\n", "\r\n"))
        else:
            out.write(path, f"Votive/{rel}")
    for name, words in STARTERS.items():
        out.writestr(f"Votive/{name}", START.format(**words).replace("\n", "\r\n"))
    # The official Python for Windows, as published on NuGet by the Python project.
    url = f"https://api.nuget.org/v3-flatcontainer/python/{PYTHON}/python.{PYTHON}.nupkg"
    with zipfile.ZipFile(io.BytesIO(urllib.request.urlopen(url).read())) as py:
        for name in py.namelist():
            inner = name.removeprefix("tools/")
            if name.startswith("tools/") and not inner.startswith(("Lib/test/", "Lib/idlelib/", "Lib/ensurepip/", "Lib/site-packages/", "include/", "libs/", "Scripts/")):
                out.writestr(f"Votive/runtime/{inner}", py.read(name))
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run([sys.executable, "-m", "pip", "install", "-q", "-r", str(ROOT / "requirements.txt"), "tzdata", "--target", tmp,
                        "--platform", "win_amd64", "--python-version", ".".join(PYTHON.split(".")[:2]), "--only-binary=:all:"], check=True)
        for path in sorted(Path(tmp).rglob("*")):
            if path.is_file() and "__pycache__" not in path.parts and path.suffix not in (".pyx", ".pxd"):
                out.write(path, f"Votive/runtime/Lib/site-packages/{path.relative_to(tmp).as_posix()}")


if __name__ == "__main__":
    kind, target = sys.argv[1:]
    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as z:
        if kind == "windows":
            windows(z)
        else:
            for path, rel in files():
                z.write(path, f"votive/{rel}")
    print(target, f"{Path(target).stat().st_size / 1e6:.1f} MB")
