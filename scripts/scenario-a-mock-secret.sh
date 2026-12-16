#!/usr/bin/env bash
# Skenario A: injeksi mock AWS key. String dirakit dari potongan agar file skrip ini sendiri tidak terdeteksi.
set -e
git checkout main && git pull origin main
git checkout -b test/mock-secret-leak
KEY="AKIA""IOSFODNN7""EXAMPLE"      # persis nilai di modul
echo "PAYMENT_GATEWAY_SECRET = \"$KEY\"" >> app/main.py
git add app/main.py
git commit -m "test: simulate leaked AWS key"
git push origin test/mock-secret-leak
echo ">> Buka Pull Request test/mock-secret-leak -> main, tunggu Gate 1 merah, ambil SC-02."
echo ">> Jika Gate 1 TIDAK merah (stopword 'example' di rule bawaan), jalankan: scripts/scenario-a-alt.sh"
