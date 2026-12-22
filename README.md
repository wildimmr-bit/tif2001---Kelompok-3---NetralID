# HitungIn

![CI](https://github.com/wildimmr-bit/tif2001---Kelompok-3---NetralID/actions/workflows/ci.yml/badge.svg)
![CD](https://github.com/wildimmr-bit/tif2001---Kelompok-3---NetralID/actions/workflows/cd-web.yml/badge.svg)

Aplikasi web untuk pelaku UMKM kuliner menghitung modal (HPP) per produk, menentukan harga jual per kanal penjualan, dan mencatat kas usaha.

- **Aplikasi online:** https://tif2001-kelompok-3-netral-id.vercel.app
- **API produksi:** https://hitungin-api.vercel.app/api/v1
- **Rilis:** [v1.0.0](https://github.com/wildimmr-bit/tif2001---Kelompok-3---NetralID/releases/tag/v1.0.0)
- **Panduan pengguna:** [docs/user_guide.md](docs/user_guide.md)
- **Spesifikasi API:** [docs/api_specifications.md](docs/api_specifications.md)
- **Skema database:** [docs/database_schema.sql](docs/database_schema.sql), ERD di [docs/database_schema.png](docs/database_schema.png)

## Fitur utama

login dan register

## Arsitektur

Frontend React (Vite) di Vercel, backend Express berjalan sebagai fungsi serverless Vercel, basis data PostgreSQL di Neon, penyimpanan gambar di Supabase Storage, pemantauan galat dengan Sentry, dan CAPTCHA Cloudflare Turnstile. Diagram lengkap ada di [docs/ci_architecture.md](docs/ci_architecture.md).

## Anggota tim

| Nama | NPM | Peran |
|---|---|---|
| Moh Faktur Rohman | 2413020114 | Client / Frontend & UI/UX Specialist
| Wildanul Ikhsan | 2413020132 | Backend & Database Engineer
| Mohammad Mahfudin | 2413020130 | QA, DevOps & Integration Specialist

## Menjalankan di komputer lokal

**Prasyarat**

- Node.js versi [v24.16.0]. Uji ini memakai Node.js.
- Branch database uji di Neon (test).
- akun Supabase Storage untuk menguji unggah gambar (wildimmr-bit's Project)

**1. Ambil kode**

```bash
git clone https://github.com/wildimmr-bit/tif2001---Kelompok-3---NetralID.git
cd REPO
```

**2. Siapkan database uji (hanya database kosong)**

Buat database baru di branch uji, lalu jalankan skema sekali:

```bash
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f docs/database_schema.sql
```

Skrip ini **hanya untuk database kosong**. Menjalankannya pada database yang sudah berisi tabel akan gagal di tengah dengan galat `already exists`. Jika itu terjadi, buat database baru dan ulangi.

**3. Backend**

```bash
cd server
cp .env.example .env
```

Isi `.env`:

| Variabel | Nilai untuk lokal |
|---|---|
| `DATABASE_URL` | String koneksi database uji |
| `JWT_SECRET` | Nilai acak, misalnya hasil `node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"` |
| `CLIENT_URL` | `http://localhost:5173` |
| `TURNSTILE_SECRET` | Kosongkan. Tanpa nilai, CAPTCHA dilewati saat lokal |
| `MAIL_API_KEY` | Kosongkan. Tanpa nilai, kode verifikasi hanya dicatat di konsol |
| `SUPABASE_*`, `SENTRY_DSN` | Kosongkan bila tidak dipakai |

```bash
npm ci
npm test
```

Tes unit dan HTTP memakai basis data tiruan, sehingga tidak memerlukan database. Tes integrasi hanya berjalan bila `TEST_DATABASE_URL` diisi dengan branch uji. Tanpa variabel itu, tes integrasi dilewati.

**4. Frontend**

```bash
cd ../client
cp .env.example .env
npm ci
```

Isi `client/.env`:

| Variabel | Nilai untuk lokal |
|---|---|
| `VITE_API_BASE_URL` | `http://localhost:5000/api/v1` |
| `VITE_SENTRY_DSN`, `VITE_TURNSTILE_SITE_KEY` | Kosongkan |

**5. Jalankan**

Terminal 1 (backend):

```bash
cd server
npm run dev
```

Terminal 2 (frontend):

```bash
cd client
npm run dev
```

Buka `http://localhost:5173`.

masuk ke halaman terbuka

## Pengujian dan CI/CD

- `npm test` di `server/` dan `client/` (unit dan HTTP dengan basis data tiruan).
- Tes integrasi (`server/tests/ingredients.integration.test.js`) memerlukan `TEST_DATABASE_URL` dan dijalankan manual. Pada `npm test` biasa tes ini dilewati.
- CI berjalan pada setiap Pull Request ke `main`.
- CD memverifikasi build produksi, lalu menguji URL produksi setelah merge.

## Lisensi

MIT License

Copyright (c) 2026 wildanul ikhsan

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.