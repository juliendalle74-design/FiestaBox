#!/usr/bin/env bash
set -e
if [ -d "flutter/.git" ]; then
  git -C flutter fetch --depth 1 origin stable && git -C flutter reset --hard FETCH_HEAD
else
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git
fi
./flutter/bin/flutter config --no-analytics
./flutter/bin/flutter pub get
./flutter/bin/flutter build web --release