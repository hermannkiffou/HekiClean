#!/usr/bin/env bash
# Construit l'APK de test branchée sur le backend Render.
#
# Important : sans --dart-define, l'app cible http://10.0.2.2:8080/api/v1,
# qui n'est joignable que depuis l'émulateur Android. Sur un téléphone
# physique cela produit « Le serveur met trop de temps à répondre ».
set -euo pipefail

cd "$(dirname "$0")/.."

API_BASE_URL="${HEKI_API_BASE_URL:-https://heki-clean-backend.onrender.com/api/v1}"
APK="build/app/outputs/flutter-apk/app-debug.apk"

flutter analyze
flutter build apk --debug --dart-define="HEKI_API_BASE_URL=$API_BASE_URL"

python3 - "$APK" "$API_BASE_URL" <<'PY'
import sys, zipfile
apk, url = sys.argv[1], sys.argv[2]
host = url.split('//', 1)[-1].split('/', 1)[0]
blob = zipfile.ZipFile(apk).read('assets/flutter_assets/kernel_blob.bin')
if host.encode() not in blob:
    sys.exit(f"ERREUR : {host} absent de l'APK, vérifiez le --dart-define.")
print(f"OK : l'APK cible bien {url}")
PY

ls -lh "$APK"
date
