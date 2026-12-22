# Changelog

Semua perubahan penting pada proyek HitungIn dicatat di sini.
Format mengikuti [Keep a Changelog](https://keepachangelog.com/id-ID/1.1.0/) dan proyek memakai [Semantic Versioning](https://semver.org/lang/id/).

## [1.0.0] - [2026-NOVEMBER-30]

Rilis stabil pertama HitungInN.

### Ditambahkan
- Pengelolaan bahan baku dengan riwayat harga dan konversi satuan (PR #39, #41, #43, #48, #49)
- Kategori, pencarian, filter, paginasi, dan unggah gambar bahan (PR #50, #54, #56)
- Perhitungan HPP dan harga jual per produk (PR #71, #72)
- Pencatatan kas masuk dan keluar (PR #74, #75)
- Dasbor ringkasan usaha (PR #61, #63, #64, #66)
- Pengaturan usaha dan nilai bawaan kalkulasi produk (PR #76, #77)
- Forum diskusi dengan chat umum (PR #78, #79, #86)
- Halaman akun untuk profil, password, dan foto profil (PR #80, #81)
- Peran pengguna dan halaman moderasi admin (PR #82, #87)
- Verifikasi email pada register dan login (PR #96, #97)
- Endpoint pemeriksaan kesehatan layanan (PR #143)

### Diubah
- Tampilan login dan register diperbarui, lalu gayanya diterapkan ke seluruh halaman (PR #94, #98) 

### Diperbaiki
- Register menolak password yang hanya berisi spasi (PR #124)

### Keamanan
- CAPTCHA Turnstile pada login dan register (PR #95)
- Pemeriksaan akun aktif saat verifikasi token (PR #82)
- Sanitasi input dan pengaturan CORS (PR #61)
- String koneksi database dihapus dari `.env.example` (PR #37)

### Dihapus
- Tes CRUD bahan, pencarian, paginasi, unggah, dan dasbor (PR #57, #62)
- Tes peran pengguna dan API chat (PR #83, #84)
### Perawatan
- Deploy ke Vercel dan workflow CD (PR #69, #70, #88, #145)
- Pemantauan galat dengan Sentry (PR #68)
- Pemeriksaan Pull Request, templat PR dan issue (PR #112, #114, #117, #119, #126, #128)
- Dependabot dan pembaruan dependensi (PR #130, #132–#141)

### Dokumentasi
- Panduan pengguna, spesifikasi API, skema database, matriks tes, dan referensi secrets (PR #47, #121, #122, #149, #151, #152)

## [0.1.0] - Sprint 1: Fondasi Sistem dan Modul Autentikasi

### Ditambahkan
- Endpoint register dan login dengan JWT dan bcrypt (PR #18)
- Halaman Login dan Register dengan validasi form (PR #17)

### Pengujian
- Unit test validasi form dengan Vitest (PR #22)
- Unit test hashing password dan token JWT dengan Jest (PR #23)

### Perawatan
- Workflow GitHub Actions untuk lint dan test pada frontend dan backend
- Konfigurasi ESLint server dan perbaikan temuan lint (PR #20)
- Script `lint:fix` pada klien (PR #21)
- Langkah test dinonaktifkan sementara lalu diaktifkan kembali (PR #19, PR #25)

### Dokumentasi
- Template review PR, `docs/ci_architecture.md`, `docs/test_matrix.md`, `docs/secrets_reference.md`
- `docs/api_specifications.md` dan `docs/database_schema.sql`

### Refaktor
- Fungsi hashing dan JWT dipindahkan ke `server/src/utils/auth.js`

[1.0.0]: https://github.com/wildimmr-bit/tif2001---Kelompok-3---NetralID/releases/tag/v1.0.0
[0.1.0]: https://github.com/wildimmr-bit/tif2001---Kelompok-3---NetralID/commits/8129198 