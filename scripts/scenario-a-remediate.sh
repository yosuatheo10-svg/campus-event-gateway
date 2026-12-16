#!/usr/bin/env bash
# Hapus baris secret. Catatan: secret tetap ada di RIWAYAT commit cabang ini (itu sebabnya cabang uji tidak boleh di-merge).
# Untuk membuat Gate 1 hijau kembali, bersihkan riwayat cabang dengan squash ke main terbaru.
set -e
git checkout test/mock-secret-leak
git fetch origin main
git reset --soft origin/main
git checkout origin/main -- app/main.py
git commit -m "fix: remove leaked key and squash history" || true
git push --force-with-lease origin test/mock-secret-leak
