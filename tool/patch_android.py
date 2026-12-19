#!/usr/bin/env python3
"""Adds the Android settings Health Connect needs. Run once after `flutter create`.

    python3 tool/patch_android.py

Safe to re-run. Patches: AndroidManifest.xml (permissions, queries, rationale
intent), MainActivity (FlutterFragmentActivity) and minSdk (26).
"""
import glob, os, re, sys

root = os.path.join("android", "app")
if not os.path.isdir(root):
    sys.exit("android/ folder not found. Run `flutter create --platforms=android .` first.")

# ---- manifest ----
mp = os.path.join(root, "src", "main", "AndroidManifest.xml")
m = open(mp, encoding="utf-8").read()
if "READ_STEPS" not in m:
    perms = "".join(
        f'    <uses-permission android:name="android.permission.health.{p}"/>\n'
        for p in ["READ_STEPS", "READ_ACTIVE_CALORIES_BURNED", "READ_SLEEP", "READ_WEIGHT",
                  "READ_HYDRATION", "READ_EXERCISE", "READ_DISTANCE", "READ_HEALTH_DATA_HISTORY"]
    ) + '    <uses-permission android:name="android.permission.ACTIVITY_RECOGNITION"/>\n'
    m = m.replace("<application", perms + "    <application", 1)
    q_items = ('<package android:name="com.google.android.apps.healthdata"/>\n'
               '        <intent><action android:name="androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE"/></intent>\n')
    if "<queries>" in m:
        m = m.replace("<queries>", "<queries>\n        " + q_items, 1)
    else:
        m = m.replace("</manifest>", "    <queries>\n        " + q_items + "    </queries>\n</manifest>", 1)
    rationale = ('            <intent-filter>\n'
                 '                <action android:name="androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE"/>\n'
                 '            </intent-filter>\n        </activity>')
    m = m.replace("</activity>", rationale, 1)
    alias = ('        <activity-alias android:name="ViewPermissionUsageActivity" android:exported="true"\n'
             '            android:targetActivity=".MainActivity" android:permission="android.permission.START_VIEW_PERMISSION_USAGE">\n'
             '            <intent-filter>\n'
             '                <action android:name="android.intent.action.VIEW_PERMISSION_USAGE"/>\n'
             '                <category android:name="android.intent.category.HEALTH_PERMISSIONS"/>\n'
             '            </intent-filter>\n'
             '        </activity-alias>\n    </application>')
    m = m.replace("</application>", alias, 1)
    open(mp, "w", encoding="utf-8").write(m)
    print("patched AndroidManifest.xml")
else:
    print("AndroidManifest.xml already patched")

# ---- MainActivity ----
for f in glob.glob(os.path.join(root, "src", "main", "**", "MainActivity.*"), recursive=True):
    s = open(f, encoding="utf-8").read()
    if "FlutterFragmentActivity" in s:
        print("MainActivity already patched"); continue
    s = s.replace("io.flutter.embedding.android.FlutterActivity", "io.flutter.embedding.android.FlutterFragmentActivity")
    s = re.sub(r"\bFlutterActivity\b", "FlutterFragmentActivity", s)
    open(f, "w", encoding="utf-8").write(s)
    print("patched", f)

# ---- minSdk ----
for g in ("build.gradle.kts", "build.gradle"):
    gp = os.path.join(root, g)
    if not os.path.exists(gp):
        continue
    s = open(gp, encoding="utf-8").read()
    s2 = re.sub(r"minSdk(Version)?(\s*=\s*|\s+)flutter\.minSdkVersion",
                lambda mo: f"minSdk{mo.group(1) or ''}{mo.group(2)}26", s)
    if s2 != s:
        open(gp, "w", encoding="utf-8").write(s2)
        print("set minSdk 26 in", g)
    else:
        print("minSdk unchanged in", g, "(check it is 26 or higher)")
