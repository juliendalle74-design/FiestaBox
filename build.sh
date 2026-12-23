#!/usr/bin/env bash
set -euo pipefail

echo "=== PWD: $(pwd) ==="
ls -la

if [ ! -f "pubspec.yaml" ]; then
  echo "ERREUR: pubspec.yaml introuvable ici (verifier Root Directory sur Vercel)."
  exit 1
fi

if [ -d "flutter/.git" ]; then
  echo "=== Mise a jour Flutter ==="
  git -C flutter remote set-url origin https://github.com/flutter/flutter.git || true
  git -C flutter fetch --depth 1 origin stable
  git -C flutter checkout -B stable FETCH_HEAD
else
  echo "=== Clone Flutter ==="
  rm -rf flutter
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git
fi

./flutter/bin/flutter --version
./flutter/bin/flutter config --no-analytics
./flutter/bin/flutter pub get
./flutter/bin/flutter build web --release