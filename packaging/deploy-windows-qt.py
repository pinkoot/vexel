import re
import shutil
import subprocess
import sys
from pathlib import Path

qt, destination = map(Path, sys.argv[1:])


def ignore_debug_plugins(directory, names):
    return [name for name in names if name.endswith("d.dll") and f"{name[:-5]}.dll" in names]


shutil.copytree(qt / "qml", destination / "qml", ignore=ignore_debug_plugins)
for plugin in ("generic", "iconengines", "imageformats", "networkinformation", "styles", "tls"):
    folder = qt / "plugins" / plugin
    if folder.is_dir():
        shutil.copytree(folder, destination / "plugins" / plugin, ignore=ignore_debug_plugins)
platform = destination / "plugins" / "platforms"
platform.mkdir(parents=True)
shutil.copyfile(qt / "plugins" / "platforms" / "qwindows.dll", platform / "qwindows.dll")

libraries = {path.name.lower(): path for path in (qt / "bin").glob("Qt6*.dll")}
binaries = list(destination.rglob("*.dll")) + list(destination.glob("*.exe"))
while binaries:
    binary = binaries.pop()
    imports = subprocess.check_output(["llvm-readobj", "--coff-imports", binary], text=True)
    for name in re.findall(r"^\s+Name: (Qt6[^\s]+\.dll)$", imports, flags=re.MULTILINE | re.IGNORECASE):
        library = libraries.get(name.lower())
        if library is None:
            raise RuntimeError(f"{binary.name} requires {name}, missing from {qt}")
        target = destination / library.name
        if not target.exists():
            shutil.copyfile(library, target)
            binaries.append(target)
