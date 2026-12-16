# Laporan Praktikum Modul 6 (Pertemuan 12) – Lab 7: DevSecOps Security Scanning Gates

## 1. Identitas Praktikan & Repositori Audit
- **Nama Lengkap & NIM Praktikan** : Yosua Theo Fraktus Michael Jagga Wali & 42430006
- **Tautan Repositori GitHub DevSecOps** : https://github.com/yosuatheo10-svg/campus-event-gateway
- **Daftar Instrumen Security Gate** : Gitleaks v8, Trivy FS/Image, dan Semgrep SAST

## 2. Analisis Konseptual DevSecOps & Troubleshooting

### 2.1 Konsep Shift-Left Security
Shift-Left Security memindahkan verifikasi keamanan ke tahap paling awal siklus pengembangan (penulisan kode, commit, Pull Request, build image). Keuntungan mendeteksi CVE dan kebocoran token pada tahap Pull Request dibandingkan saat aplikasi sudah berjalan di produksi:
1. **Biaya remediasi jauh lebih rendah.** Mengganti base image atau menghapus token di PR hanya butuh satu commit; di produksi diperlukan rotasi kredensial darurat, rebuild, redeploy, dan investigasi insiden.
2. **Paparan risiko nol.** Artefak rentan tidak pernah sampai ke Container Registry maupun server produksi, sehingga tidak ada jendela waktu bagi penyerang.
3. **Umpan balik cepat dan kontekstual.** Pengembang langsung melihat baris/paket penyebab sementara konteks perubahan masih segar.
4. **Penegakan otomatis dan konsisten.** Dengan `exit-code: '1'` dan Branch Protection, kebijakan tidak bergantung pada kedisiplinan manual.
5. **Jejak audit.** Laporan JSON/SARIF tersimpan sebagai bukti kepatuhan pada setiap perubahan.

### 2.2 Analisis Klasifikasi CVSS (HIGH vs CRITICAL)
CVSS v3.1: **HIGH** = skor 7.0–8.9, **CRITICAL** = skor 9.0–10.0 (pada umumnya dapat dieksploitasi dari jaringan, tanpa autentikasi, berdampak besar pada kerahasiaan/integritas/ketersediaan).

Ringkasan temuan pada `python:3.8.5-buster` (**isi dari log SC-03 Anda**):
| Jumlah CRITICAL | Jumlah HIGH | Contoh paket terdampak | Jenis kerentanan |
|---|---|---|---|
| [ISI] | [ISI] | [mis. libc6, openssl, libssl1.1, curl, ...] | [mis. buffer overflow, RCE, memory corruption, ...] |

Mitigasi migrasi ke `python:3.12-slim`:
- Debian Buster sudah **end-of-life** sehingga tidak lagi menerima patch keamanan; image slim berbasis rilis Debian yang masih didukung dan menerima pembaruan.
- Varian `slim` hanya memuat paket minimum (tanpa kompiler dan banyak pustaka dev), sehingga **permukaan serangan dan jumlah paket yang dapat memiliki CVE berkurang drastis**.
- Python 3.8 sendiri sudah EOL; Python 3.12 masih mendapat pembaruan keamanan.
- Hasil: Trivy melaporkan 0 CVE HIGH/CRITICAL (dengan `--ignore-unfixed`) dan gerbang kembali hijau (lihat SC-04).

### 2.3 Jawaban 3 Kasus Troubleshooting (Tahap 4)
**1. Peran `fetch-depth: 0`.** `actions/checkout@v4` secara bawaan hanya mengambil satu commit terakhir (shallow clone, depth 1). Gitleaks memindai riwayat commit; jika hanya commit terakhir tersedia, secret yang ditulis pada commit sebelumnya dalam PR yang sama, lalu "dihapus" pada commit berikutnya, tidak terlihat. Menghapus kunci di commit baru tidak menghapusnya dari objek `.git`, sehingga `fetch-depth: 0` (riwayat penuh) wajib agar seluruh commit diaudit.

**2. Kondisi `if: always()`.** Secara bawaan sebuah step dijalankan hanya jika step sebelumnya sukses. Trivy dengan `exit-code: '1'` membuat job berstatus gagal tepat ketika ada temuan, yaitu saat laporan paling dibutuhkan. Tanpa `if: always()`, step `upload-artifact` dan `upload-sarif` dilewati sehingga laporan JSON/SARIF hilang dan bukti audit tidak tersimpan. Dengan `if: always()` laporan tetap diunggah walaupun gerbang gagal, tanpa mengubah status gagal pipeline.

**3. Mencegah bypass manual.** Atur di *Settings → Branches → Branch protection rule* (atau *Rulesets*) untuk `main`: aktifkan **Require a pull request before merging**; aktifkan **Require status checks to pass before merging** dan **Require branches to be up to date**, lalu pilih check `Gate 1 - Secret Detection (Gitleaks)`, `Gate 2 - SAST & Misconfig Scan (Trivy FS)`, `Gate 3 - Container Image CVE Gate (Trivy)` (serta `Gate 2b - SAST (Semgrep)`); aktifkan **Do not allow bypassing the above settings** (berlaku juga untuk admin); nonaktifkan force push dan penghapusan cabang. Tombol Merge akan terkunci selama ada status check merah. Jangan memakai `continue-on-error: true` pada step pemindai.

## 3. Bukti Screenshot & Logbook Pengujian (SC-01 s.d. SC-05)

| Kode Uji | Skenario Pengujian | Bukti Screenshot | Indikator Verifikasi | Status |
|---|---|---|---|---|
| SEC-01 | Pemindaian Lokal Gitleaks & Trivy Image v1.0.0 | ![SC-01](docs/screenshots/sc01-tahap1-local-trivygitleaks.png) | 0 secret bocor & 0 CVE HIGH/CRITICAL pada image produksi | PASS/FAIL |
| SEC-02 | Simulasi Injeksi Mock Secret (kunci AWS tiruan) | ![SC-02](docs/screenshots/sc02-tahap3-gitleaks-blocked.png) | Gate 1 Gitleaks FAILED (exit code 1) & blokir PR | PASS/FAIL |
| SEC-03 | Simulasi Base Image Rentan (`python:3.8.5-buster`) | ![SC-03](docs/screenshots/sc03-tahap3-trivy-cve-aborted.png) | Gate 3 Trivy ABORTED (exit code 1) + laporan JSON | PASS/FAIL |
| SEC-04 | Remediasi Base Image & Ekspor Laporan SARIF/JSON | ![SC-04](docs/screenshots/sc04-tahap3-remediated-passed.png) | Seluruh 3 gate hijau & artefak terunggah | PASS/FAIL |
| SEC-05 | Studi Kasus Mandiri: Custom Rule `.gitleaks.toml` & SAST | ![SC-05](docs/screenshots/sc05-tahap5-mandiri-custom-rules.png) | Token kustom `UNDIKNAS-SEC-*` & `shell=True` terdeteksi & diblokir | PASS/FAIL |

### Penjelasan SC-01: `trivy fs` vs `trivy image`
- `trivy fs` memindai **kode sumber dan berkas konfigurasi di filesystem** (`requirements.txt`, `Dockerfile`, IaC) untuk dependensi rentan dan misconfiguration; berjalan sebelum image dibangun.
- `trivy image` memindai **image yang sudah dibangun**: paket OS di tiap layer (dpkg/apk) beserta pustaka aplikasi terinstal (termasuk dependensi transitif), sehingga mencakup CVE pada base image.
