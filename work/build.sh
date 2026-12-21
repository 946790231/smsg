#!/bin/zsh
set -e
cd "$(dirname "$0")"
rm -rf ext_build/classes ext_build/classes2.dex ext_build/classes.dex ext_build/signed
mkdir -p ext_build/classes
javac -source 8 -target 8 -Xlint:-options -classpath "tools/android.jar:tools/json.jar" -d ext_build/classes ext_src/stub/com/single/gm/LocalServer.java ext_src/src/com/single/gm/LocalServerExt.java
rm -f ext_build/classes/com/single/gm/LocalServer.class 'ext_build/classes/com/single/gm/LocalServer$Client.class'
java -cp "tools/jadxlibs/*" com.android.dx.command.Main --dex --min-sdk-version=21 --output=ext_build/classes2.dex ext_build/classes
if [ ! -f smali_out/com/single/gm/LocalServer.smali ]; then
  rm -rf smali_out
  java -cp "tools/jadxlibs/*" com.android.tools.smali.baksmali.Main d apktool_test/classes.dex -o smali_out
fi
python3 patch_smali.py
java -cp "tools/jadxlibs/*" com.android.tools.smali.smali.Main a smali_patched -o ext_build/classes.dex
# rebuild base apk with patched manifest (version 1.3.5 / versionCode 18) and extra assets
cp ext_assets/ext_skills.json apktool_test/assets/ext_skills.json
cp ext_assets/ext_tower.json apktool_test/assets/ext_tower.json
cp ext_assets/ext_drops.json apktool_test/assets/ext_drops.json
java -jar tools/apktool.jar b apktool_test -o ext_build/base_apktool.apk > /dev/null 2>&1
python3 build_apk.py ext_build/shenmo_ext_unsigned.apk ext_build/base_apktool.apk
mkdir -p ext_build/signed
java -jar tools/uber-apk-signer.jar --allowResign -a ext_build/shenmo_ext_unsigned.apk -o ext_build/signed > ext_build/sign.log 2>&1
tail -2 ext_build/sign.log
ls -la ext_build/signed/*.apk
