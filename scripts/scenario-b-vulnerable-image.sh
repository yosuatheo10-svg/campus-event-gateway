#!/usr/bin/env bash
# Skenario B: downgrade base image ke python:3.8.5-buster.
# requirements dikembalikan ke versi lama (kompatibel Python 3.8) agar docker build SUKSES dan yang gagal adalah Trivy (CVE), bukan pip.
set -e
git checkout main && git pull origin main
git checkout -b test/vulnerable-base-image
sed -i '1s|.*|FROM python:3.8.5-buster|' Dockerfile
cat > requirements.txt <<'REQ'
fastapi==0.115.0
uvicorn==0.30.6
pydantic==2.9.2
REQ
git add Dockerfile requirements.txt
git commit -m "test: downgrade base image to python 3.8 buster"
git push origin test/vulnerable-base-image
echo ">> Buka PR test/vulnerable-base-image -> main, tunggu Gate 3 merah, ambil SC-03."
