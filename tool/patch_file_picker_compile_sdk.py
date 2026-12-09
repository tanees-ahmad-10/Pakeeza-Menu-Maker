from pathlib import Path
import os
import re

pub_cache = Path(os.environ.get("PUB_CACHE", Path.home() / ".pub-cache"))
matches = list(pub_cache.glob("hosted/pub.dev/file_picker-*/android/build.gradle*"))
if not matches:
    raise SystemExit("Could not locate the resolved file_picker Android Gradle file")

patched = False
for path in matches:
    content = path.read_text()
    updated, count = re.subn(
        r"(\\bcompileSdk(?:Version)?\\s*=?\\s*)(?:flutter\\.compileSdkVersion|\\d+)",
        r"\\g<1>36",
        content,
        count=1,
    )
    if count:
        path.write_text(updated)
        patched = True
        print(f"Set file_picker compile SDK to 36 in {path}")
        break

if not patched:
    raise SystemExit("Could not find file_picker compileSdk declaration to update")
