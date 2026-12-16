#!/usr/bin/env bash
# Latihan Mandiri #1: uji aturan kustom undiknas-internal-api-key
set -e
git checkout main && git pull origin main
git checkout -b test/custom-gitleaks-rule
TOKEN="UNDIKNAS-SEC-""9876543210ABCDEF"
echo "INTERNAL_API_KEY = \"$TOKEN\"" >> app/main.py
git add app/main.py
git commit -m "test: simulate leaked internal campus token"
git push origin test/custom-gitleaks-rule
