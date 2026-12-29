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
KEYSTORE="${RICKSHAW_KEYSTORE:-$D/debug.keystore}"
if [ ! -f "$KEYSTORE" ]; then keytool -genkeypair -keystore "$KEYSTORE" -storepass android -keypass android -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Indian Rickshaw Debug,O=AK Enterprise,C=IN" -noprompt; fi
"$BT/apksigner" sign --ks "$KEYSTORE" --ks-key-alias androiddebugkey --ks-pass pass:android --key-pass pass:android --out Indian-Rickshaw-v2.3.apk "$D/aligned.apk"
"$BT/apksigner" verify --verbose --print-certs Indian-Rickshaw-v2.3.apk

sha256sum Indian-Rickshaw-v2.3.apk > Indian-Rickshaw-v2.3.apk.sha256
