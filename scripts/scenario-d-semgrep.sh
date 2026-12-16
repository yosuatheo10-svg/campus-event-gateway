#!/usr/bin/env bash
# Latihan Mandiri #2: endpoint rentan shell injection + aktifkan Semgrep
set -e
git checkout main && git pull origin main
git checkout -b test/semgrep-shell-injection
cp extras/semgrep.yml.txt .github/workflows/semgrep.yml
sed -i '1i import subprocess' app/main.py
sed -n '/^@app.get("\/api\/ping")/,$p' extras/vulnerable_endpoint.py.txt >> app/main.py
git add .
git commit -m "test: add vulnerable endpoint and semgrep gate"
git push origin test/semgrep-shell-injection
