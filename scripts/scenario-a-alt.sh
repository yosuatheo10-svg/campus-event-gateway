#!/usr/bin/env bash
# Cadangan jika key berakhiran EXAMPLE di-allowlist oleh Gitleaks: ganti dengan nilai yang tetap berpola AWS key.
set -e
git checkout test/mock-secret-leak
sed -i '/PAYMENT_GATEWAY_SECRET/d' app/main.py
KEY="AKIA""IOSFODNN7""ABCDEFG"
echo "PAYMENT_GATEWAY_SECRET = \"$KEY\"" >> app/main.py
git add app/main.py
git commit -m "test: simulate leaked AWS key (alt pattern)"
git push origin test/mock-secret-leak
