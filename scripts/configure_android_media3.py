from pathlib import Path
import re

root = Path("cross_platform/android/app")
gradle = root / "build.gradle"
if not gradle.exists():
    gradle = root / "build.gradle.kts"
if not gradle.exists():
    raise SystemExit("Generated Android app Gradle file was not found.")

text = gradle.read_text()
namespace = re.search(r'namespace\s*(?:=\s*)?["\']([^"\']+)["\']', text)
if not namespace:
    namespace = re.search(r'applicationId\s*(?:=\s*)?["\']([^"\']+)["\']', text)
if not namespace:
    raise SystemExit("Could not determine the generated Android namespace.")
package_name = namespace.group(1)
package_dir = root / "src" / "main" / "kotlin" / Path(*package_name.split("."))
package_dir.mkdir(parents=True, exist_ok=True)

dependencies = [
    "androidx.media3:media3-common:1.11.1",
    "androidx.media3:media3-effect:1.11.1",
    "androidx.media3:media3-transformer:1.11.1",
]
missing = [item for item in dependencies if item not in text]
if missing:
    if gradle.suffix == ".kts":
        block = "\ndependencies {\n" + "".join(f'    implementation("{item}")\n' for item in missing) + "}\n"
    else:
        block = "\ndependencies {\n" + "".join(f'    implementation "{item}"\n' for item in missing) + "}\n"
    text += block
    gradle.write_text(text)

source = Path("scripts/android/MainActivity.kt.template").read_text()
(package_dir / "MainActivity.kt").write_text(source.replace("__PACKAGE__", package_name))
print(f"Configured Media3 Transformer for {package_name}")

# Voice Studio requires microphone access at runtime.
manifest = root / "src" / "main" / "AndroidManifest.xml"
if manifest.exists():
    manifest_text = manifest.read_text()
    permission = '<uses-permission android:name="android.permission.RECORD_AUDIO" />'
    if permission not in manifest_text:
        manifest_text = manifest_text.replace("<application", permission + "\\n    <application", 1)
        manifest.write_text(manifest_text)
