from pathlib import Path
import os
import re

pub_cache = Path(os.environ.get("PUB_CACHE", Path.home() / ".pub-cache"))
matches = list(pub_cache.glob("hosted/pub.dev/*/android/build.gradle*"))
if not matches:
    raise SystemExit("Could not locate resolved Flutter plugin Android Gradle files")

patched = 0
for path in matches:
    content = path.read_text()
    updated, count = re.subn(
        r"(\bcompileSdk(?:Version)?\s*=?\s*)(?:flutter\.compileSdkVersion|\d+)",
        r"\g<1>36",
        content,
        count=1,
    )
    if count:
        path.write_text(updated)
        patched += 1
        print(f"Set plugin compile SDK to 36 in {path}")

if patched == 0:
    raise SystemExit("Could not find plugin compileSdk declarations to update")
