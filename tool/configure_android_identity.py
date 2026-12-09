from pathlib import Path
import re

root = Path("android")
app_gradle = root / "app/build.gradle.kts"
if app_gradle.exists():
    gradle_text = app_gradle.read_text()
    gradle_text, replacements = re.subn(
        r'compileSdk\s*=\s*[^\n]+',
        'compileSdk = 36',
        gradle_text,
        count=1,
    )
    if replacements == 0:
        raise SystemExit("Could not set Android compileSdk to API 36")
    app_gradle.write_text(gradle_text)

manifest = root / "app/src/main/AndroidManifest.xml"
if not manifest.exists():
    raise SystemExit("Generated AndroidManifest.xml was not found")

text = manifest.read_text()
pattern = re.compile(r'(<activity\b(?=[^>]*android:name="[^"]*MainActivity")[^>]*>)(.*?)(</activity>)', re.S)
match = pattern.search(text)
if not match:
    raise SystemExit("MainActivity declaration was not found")
body = re.sub(r'\s*<intent-filter>.*?</intent-filter>', '', match.group(2), flags=re.S)
text = text[:match.start()] + match.group(1) + body + match.group(3) + text[match.end():]

aliases = """
        <activity-alias android:name=".MainActivityClassic" android:targetActivity=".MainActivity"
            android:label="Pakeeza Menu Maker" android:icon="@drawable/ic_launcher_classic"
            android:enabled="true" android:exported="true">
            <intent-filter><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LAUNCHER"/></intent-filter>
        </activity-alias>
        <activity-alias android:name=".MainActivityMinimal" android:targetActivity=".MainActivity"
            android:label="Pakeeza Menu" android:icon="@drawable/ic_launcher_minimal"
            android:enabled="false" android:exported="true">
            <intent-filter><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LAUNCHER"/></intent-filter>
        </activity-alias>
        <activity-alias android:name=".MainActivityNaan" android:targetActivity=".MainActivity"
            android:label="Pakeeza Naan Shop" android:icon="@drawable/ic_launcher_naan"
            android:enabled="false" android:exported="true">
            <intent-filter><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LAUNCHER"/></intent-filter>
        </activity-alias>
"""
text = text.replace("</application>", aliases + "\n    </application>")
manifest.write_text(text)

main_files = list((root / "app/src/main/kotlin").rglob("MainActivity.kt"))
if not main_files:
    raise SystemExit("Generated MainActivity.kt was not found")
main = main_files[0]
package = re.search(r'^package\s+([\w.]+)', main.read_text(), re.M).group(1)
kotlin = f'''package {package}

import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.BitmapFactory
import android.graphics.drawable.Icon
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {{
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {{
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pakeeza/app_identity")
            .setMethodCallHandler {{ call, result ->
                when (call.method) {{
                    "setLauncher" -> {{
                        val selected = call.argument<String>("alias") ?: "classic"
                        val aliases = mapOf(
                            "classic" to "{package}.MainActivityClassic",
                            "minimal" to "{package}.MainActivityMinimal",
                            "naan" to "{package}.MainActivityNaan"
                        )
                        if (selected !in aliases) {{
                            result.error("invalid_alias", "Unknown launcher style", null)
                        }} else {{
                            aliases.forEach {{ (key, className) ->
                                packageManager.setComponentEnabledSetting(
                                    ComponentName(packageName, className),
                                    if (key == selected) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                                    else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                                    PackageManager.DONT_KILL_APP
                                )
                            }}
                            result.success(true)
                        }}
                    }}
                    "pinCustomShortcut" -> {{
                        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {{
                            result.error("unsupported_android", "Custom shortcuts require Android 8.0 or newer.", null)
                            return@setMethodCallHandler
                        }}
                        val label = call.argument<String>("name")?.trim()
                        val bytes = call.argument<ByteArray>("imageBytes")
                        if (label.isNullOrEmpty() || bytes == null || bytes.isEmpty()) {{
                            result.error("invalid_shortcut", "A shortcut name and image are required.", null)
                            return@setMethodCallHandler
                        }}
                        try {{
                            val options = BitmapFactory.Options().apply {{ inJustDecodeBounds = true }}
                            BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options)
                            if (options.outWidth <= 0 || options.outHeight <= 0) {{
                                result.error("invalid_image", "The selected file is not a supported image.", null)
                                return@setMethodCallHandler
                            }}
                            var sampleSize = 1
                            while (options.outWidth / sampleSize > 192 || options.outHeight / sampleSize > 192) {{
                                sampleSize *= 2
                            }}
                            options.inJustDecodeBounds = false
                            options.inSampleSize = sampleSize
                            val bitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options)
                            if (bitmap == null) {{
                                result.error("invalid_image", "Could not decode the selected image.", null)
                                return@setMethodCallHandler
                            }}
                            val manager = getSystemService(ShortcutManager::class.java)
                            if (!manager.isRequestPinShortcutSupported) {{
                                result.error("pin_not_supported", "This launcher does not support pinned shortcuts.", null)
                                return@setMethodCallHandler
                            }}
                            val intent = Intent(this, MainActivity::class.java).apply {{
                                action = Intent.ACTION_MAIN
                                addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP)
                            }}
                            val shortcut = ShortcutInfo.Builder(this, "pakeeza_custom_home_shortcut")
                                .setShortLabel(label.take(25))
                                .setLongLabel(label.take(40))
                                .setIcon(Icon.createWithBitmap(bitmap))
                                .setIntent(intent)
                                .build()
                            result.success(manager.requestPinShortcut(shortcut, null))
                        }} catch (error: Exception) {{
                            result.error("shortcut_failed", error.message ?: "Could not create shortcut.", null)
                        }}
                    }}
                    else -> result.notImplemented()
                }}
            }}
    }}
}}
'''
main.write_text(kotlin)

drawable = root / "app/src/main/res/drawable"
drawable.mkdir(parents=True, exist_ok=True)
icons = {
    "ic_launcher_classic.xml": '<path fillColor="#245447" d="M0 0h48v48H0z"/><path fillColor="#FFFFFF" d="M24 8c-1.2 0-2.2.8-2.6 2L18 20h-7c-2.2 0-3.1 2.8-1.3 4l5.7 4.1-2.2 6.7c-.7 2.1 1.7 3.8 3.5 2.5l7.3-5.3 7.3 5.3c1.8 1.3 4.2-.4 3.5-2.5l-2.2-6.7 5.7-4.1c1.8-1.3.9-4-1.3-4h-7l-3.4-10c-.4-1.2-1.4-2-2.6-2z"/>',
    "ic_launcher_minimal.xml": '<path fillColor="#F2E9D8" d="M0 0h48v48H0z"/><path fillColor="#245447" d="M8 30h32v5H8zM12 23h24v5H12zM16 16h16v5H16z"/>',
    "ic_launcher_naan.xml": '<path fillColor="#8A4B2A" d="M0 0h48v48H0z"/><path fillColor="#FFE3A6" d="M24 8c-8 0-14 7-14 15 0 7 6 13 14 13s14-6 14-13C38 15 32 8 24 8zm-7 12a2 2 0 1 1 0-4 2 2 0 0 1 0 4zm14 0a2 2 0 1 1 0-4 2 2 0 0 1 0 4zM19 27h10v3H19z"/>',
}
for name, paths in icons.items():
    paths = paths.replace('<path fillColor=', '<path android:fillColor=').replace(' d=', ' android:pathData=')
    (drawable / name).write_text(f'<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="48dp" android:height="48dp" android:viewportWidth="48" android:viewportHeight="48">{paths}</vector>')
print("Configured three selectable Android launcher identities.")
