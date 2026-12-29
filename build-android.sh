#!/usr/bin/env bash
set -euo pipefail
SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:?Android SDK required}}"
BT="$SDK/build-tools/35.0.0"
JAR="$SDK/platforms/android-35/android.jar"
test -f "$JAR"
mkdir -p build/android/{assets,res/drawable,gen,classes,dex}
D=build/android
cp index.html three.module.js THREE-LICENSE.txt manifest.webmanifest icon-192.png icon-512.png sw.js bombay-facades.jpg rickshaw-photo.jpg rickshaw-reference.jpg city-surfaces.jpg passenger-faces.jpg pedestrian-clothes.jpg airport-photos.jpg traffic-photos.jpg dry-road-photos.jpg suburb-facades.jpg voices-driver-v23.mp3 voices-man.mp3 voices-man-v20.mp3 voices-woman.mp3 "$D/assets/"
cp icon-192.png "$D/res/drawable/icon.png"
"$BT/aapt2" compile --dir "$D/res" -o "$D/resources.zip"
"$BT/aapt2" link -I "$JAR" --manifest AndroidManifest.xml --java "$D/gen" -A "$D/assets" -o "$D/unsigned.apk" "$D/resources.zip"
javac -source 8 -target 8 -classpath "$JAR" -d "$D/classes" MainActivity.java $(find "$D/gen" -name '*.java')
"$BT/d8" --lib "$JAR" --min-api 23 --output "$D/dex" $(find "$D/classes" -name '*.class')
(cd "$D/dex" && zip -q ../unsigned.apk classes.dex)
"$BT/zipalign" -p -f 4 "$D/unsigned.apk" "$D/aligned.apk"
# Release signing is intentionally fail-closed. GitHub supplies an encrypted Actions secret.
APK=Indian-Rickshaw-v2.3.1.apk
export APK
export BT
python3 - <<'SIGN'
import os, json, base64, subprocess, tempfile
from pathlib import Path
secret = os.environ.pop("RICKSHAW_RELEASE_SIGNING", "")
if not secret:
    raise SystemExit("Missing RICKSHAW_RELEASE_SIGNING secret; refusing to publish an unstable signature.")
bundle = json.loads(secret)
with tempfile.TemporaryDirectory(prefix="rickshaw-sign-") as directory:
    path = Path(directory) / "release.p12"
    path.write_bytes(base64.b64decode(bundle["keystore"], validate=True))
    path.chmod(0o600)
    env = dict(os.environ, RICKSHAW_KEY_PASS=bundle["password"])
    subprocess.run([os.environ["BT"]+"/apksigner", "sign", "--ks", str(path), "--ks-key-alias", "rickshawrelease", "--ks-pass", "env:RICKSHAW_KEY_PASS", "--key-pass", "env:RICKSHAW_KEY_PASS", "--out", os.environ["APK"], "build/android/aligned.apk"], env=env, check=True)
SIGN
"$BT/apksigner" verify --verbose --print-certs "$APK" | tee "${APK}.cert.txt"
grep -qi 'a24d0769e965a6785fe183d1f18b7f729f18921696072530363b0b0a92b400bf' "${APK}.cert.txt" || { echo 'Unexpected release signing identity'; exit 1; }
sha256sum "$APK" > "${APK}.sha256"
