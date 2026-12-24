#!/bin/bash
# 📱 iOS Simulator + Safari ـا ڕاستی ➔ ڤیدیۆ و وێنە ل branch shots-ios-dev
set -x
O=/tmp/ios; mkdir -p $O
python3 .github/scripts/gzip_server.py 8080 build/web > /tmp/http.log 2>&1 &
xcrun simctl list devices available | grep iPhone | head -20 | tee $O/devices.txt
ID=$(xcrun simctl list devices available | grep -E "iPhone 1[5-9] Pro Max|iPhone 1[5-9] Pro|iPhone" | head -1 | grep -oE "[0-9A-F-]{36}")
xcrun simctl boot "$ID"; xcrun simctl bootstatus "$ID" -b
xcrun simctl openurl booted "http://localhost:8080/build_id.txt"; sleep 25
rec() { # ناڤ، لینک، چرکە
  xcrun simctl io booted recordVideo --codec=h264 --force $O/$1.mov & P=$!; sleep 2
  xcrun simctl openurl booted "http://localhost:8080/$2"; sleep $3
  xcrun simctl io booted screenshot --type=jpeg $O/$1.jpg; kill -INT $P; wait $P
}
rec start "" 25
rec start2 "?again=1" 15
rec piko "?demo=piko&clip=jump&theme=dark" 25
rec home "?demo=home&reg=1&theme=dark&quiet=1" 20
rec chat "?demo=chat&e=1&theme=dark" 15
which ffmpeg || brew install ffmpeg >/dev/null 2>&1
for f in $O/*.mov; do ffmpeg -y -loglevel error -i $f -vf "scale=402:-2" -r 60 -crf 26 ${f%.mov}.mp4 && rm $f; done
cp /tmp/http.log $O/http.txt; ls -la $O
cd $O && git init -q && git checkout -q -b shots-ios && git add . && git -c user.name=ci -c user.email=ci@users.noreply.github.com commit -qm "ios ${GITHUB_SHA::7}" \
 && git push -qf "https://x-access-token:${GH_TOKEN}@github.com/${GITHUB_REPOSITORY}.git" shots-ios:shots-ios-dev
