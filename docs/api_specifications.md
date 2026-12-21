# API Specifications HitungIn

Dokumen ini merinci kontrak REST API HitungIn sesuai implementasi di `server/src/`. Setiap endpoint dicantumkan dengan method, path, autentikasi, body, respons sukses, dan galat.

## Informasi Umum

| Item | Nilai |
| --- | --- |
| Base URL produksi | `https://hitungin-api.vercel.app/api/v1` |
| Base URL lokal | `http://localhost:5000/api/v1` (port sesuai `PORT` pada `server/.env`) |
| Format data | JSON, kecuali unggah gambar (`multipart/form-data`) |
| Header body | `Content-Type: application/json` |
| Autentikasi | `Authorization: Bearer <token>` pada endpoint bertanda Token |

## Ringkasan Endpoint

| Modul | Jumlah | Autentikasi |
| --- | --- | --- |
| Autentikasi | 4 | Publik |
| Kategori dan bahan | 7 | Token |
| Dasbor | 1 | Token |
| Produk | 4 | Token |
| Kas | 4 | Token |
| Pengaturan | 2 | Token |
| Forum | 6 | Token |
| Akun | 5 | Token |
| Chat | 3 | Token |
| Admin | 4 | Token dan peran `admin` / `super_admin` |
| Kesehatan | 1 | Publik |
| **Total** | **41** | |

---

## 1. Autentikasi

Base path: `/auth`

### 1.1 Register

- **Method:** `POST` · **URL:** `/api/v1/auth/register` · **Token:** tidak (publik)

**Body**

| Field | Tipe | Wajib | Aturan |
| --- | --- | --- | --- |
| `name` | string | Ya | Disimpan setelah dipangkas spasi di tepinya |
| `email` | string | Ya | Dipangkas dan diubah ke huruf kecil. Unik tanpa membedakan huruf besar dan kecil |
| `password` | string | Ya | Minimal 8, maksimal 72 karakter, tidak boleh hanya spasi |
| `captchaToken` | string | Ya bila CAPTCHA aktif | Token Cloudflare Turnstile |

```json
{
  "name": "Uji Tiga",
  "email": "uji3@example.com",
  "password": "rahasia123",
  "captchaToken": "<token dari widget>"
}
```

**Respons sukses:** `201 Created`

```json
{
  "message": "Registrasi berhasil. Cek email Anda untuk kode verifikasi.",
  "data": { "email": "uji3@example.com" }
}
```

**Respons galat**

| Status | Kondisi | `message` |
| --- | --- | --- |
| 400 | Field wajib kosong | `Nama, email, dan password wajib diisi` |
| 400 | `name` atau `password` bukan string | `Data tidak valid` |
| 400 | Password hanya spasi | `Password tidak boleh hanya berisi spasi` |
| 400 | Password kurang dari 8 karakter | `Password minimal 8 karakter` |
| 400 | Password lebih dari 72 karakter | `Password maksimal 72 karakter` |
| 400 | CAPTCHA tidak valid | `Verifikasi CAPTCHA gagal, coba lagi` |
| 409 | Email sudah terdaftar | `Email sudah terdaftar` |
| 429 | Melebihi batas laju | Lihat bagian Batas Laju |
| 500 | Kesalahan server | `Terjadi kesalahan server` |

Urutan pemeriksaan: field wajib, tipe, password spasi, panjang minimum, panjang maksimum, CAPTCHA, lalu basis data. Input yang salah tidak pernah menyentuh basis data. Bila pengiriman email verifikasi gagal, akun tetap tersimpan dan pengguna dapat meminta kirim ulang kode.

### 1.2 Login

- **Method:** `POST` · **URL:** `/api/v1/auth/login` · **Token:** tidak (publik)

**Body**

| Field | Tipe | Wajib | Aturan |
| --- | --- | --- | --- |
| `email` | string | Ya | Dipangkas dan diubah ke huruf kecil |
| `password` | string | Ya | Harus string |
| `captchaToken` | string | Ya bila CAPTCHA aktif | Token Cloudflare Turnstile |

```json
{
  "email": "uji3@example.com",
  "password": "rahasia123",
  "captchaToken": "<token dari widget>"
}
```

**Respons sukses:** `200 OK`

```json
{
  "message": "Login berhasil",
  "token": "<JWT>",
  "user": {
    "id": "<uuid>",
    "name": "Uji Tiga",
    "email": "uji3@example.com",
    "role": "user"
  }
}
```

**Respons galat**

| Status | Kondisi | `message` (dan `code`) |
| --- | --- | --- |
| 400 | Email atau password kosong | `Email dan password wajib diisi` |
| 400 | `password` bukan string | `Data tidak valid` |
| 400 | CAPTCHA tidak valid | `Verifikasi CAPTCHA gagal, coba lagi` |
| 401 | Email tidak terdaftar | `Email atau password salah` |
| 401 | Password salah | `Email atau password salah` |
| 403 | Akun dinonaktifkan | `Akun dinonaktifkan` |
| 403 | Email belum diverifikasi | `Email belum diverifikasi`, `code: "EMAIL_NOT_VERIFIED"` |
| 429 | Melebihi batas laju | Lihat bagian Batas Laju |
| 500 | Kesalahan server | `Terjadi kesalahan server` |

Pesan `401` untuk email tidak terdaftar dan password salah sengaja disamakan. Status akun (`403`) hanya diperiksa setelah password cocok.

### 1.3 Verifikasi Email

- **Method:** `POST` · **URL:** `/api/v1/auth/verify-email` · **Token:** tidak (publik)

**Body**

| Field | Tipe | Wajib | Aturan |
| --- | --- | --- | --- |
| `email` | string | Ya | Dipangkas dan diubah ke huruf kecil |
| `code` | string | Ya | Tepat 6 digit angka, berupa string |

```json
{ "email": "uji3@example.com", "code": "123456" }
```

**Respons sukses:** `200 OK`

```json
{ "message": "Email terverifikasi. Silakan masuk." }
```

Endpoint ini tidak mengembalikan token; pengguna harus login setelahnya.

**Respons galat**

| Status | Kondisi | `message` |
| --- | --- | --- |
| 400 | Email kosong atau kode bukan 6 digit string | `Kode harus 6 digit angka` |
| 400 | Akun tidak ada, sudah terverifikasi, kode salah, kedaluwarsa (15 menit), atau percobaan habis (5 kali) | `Kode salah atau sudah kedaluwarsa` |
| 429 | Melebihi batas laju | Lihat bagian Batas Laju |
| 500 | Kesalahan server | `Terjadi kesalahan server` |

### 1.4 Kirim Ulang Kode Verifikasi

- **Method:** `POST` · **URL:** `/api/v1/auth/resend-code` · **Token:** tidak (publik)

**Body**

| Field | Tipe | Wajib | Aturan |
| --- | --- | --- | --- |
| `email` | string | Ya | Dipangkas dan diubah ke huruf kecil |

```json
{ "email": "uji3@example.com" }
```

**Respons sukses:** `200 OK`

```json
{ "message": "Jika email terdaftar, kode baru telah dikirim." }
```

**Respons galat**

| Status | Kondisi | `message` |
| --- | --- | --- |
| 400 | Email kosong | `Email wajib diisi` |
| 429 | Melebihi batas laju | Lihat bagian Batas Laju |

**Batasan:** Untuk semua kondisi lain (akun tidak ada, sudah terverifikasi, jeda kurang dari 60 detik sejak kode terakhir, maupun kesalahan server), endpoint ini selalu mengembalikan `200` dengan pesan yang sama guna mencegah enumerasi email. Konsekuensinya, kegagalan server tampak sebagai sukses di sisi klien.

---

## 2. Kategori dan Bahan

Semua endpoint pada bagian ini wajib memakai token (`verifyToken`). Pengguna hanya dapat mengakses bahan miliknya sendiri.

### 2.1 Daftar Kategori

- **Method:** `GET` · **URL:** `/api/v1/categories` · **Token:** ya

**Respons sukses:** `200 OK`

```json
{
  "message": "Daftar kategori",
  "data": [
    { "id": 1, "name": "Beras, Tepung & Bahan Kering" }
  ]
}
```

**Galat:** `401`, `500`.

### 2.2 Daftar Bahan

- **Method:** `GET` · **URL:** `/api/v1/ingredients?search=&category=&page=&limit=` · **Token:** ya

**Query Parameter**

| Parameter | Aturan | Bawaan |
| --- | --- | --- |
| `search` | Maksimal 100 karakter. Tidak membedakan huruf besar/kecil (`ILIKE`). Karakter `%`, `_`, dan `\` diperlakukan literal | kosong |
| `category` | Satu atau lebih ID dipisah koma, maksimal 10 (contoh `1,3`) | semua |
| `page` | Bilangan bulat mulai dari 1 | `1` |
| `limit` | Bilangan bulat 1 sampai 50 | `10` |

`offset = (page - 1) * limit`. Halaman di luar jangkauan mengembalikan `data: []` dengan metadata yang benar.

**Respons sukses:** `200 OK`

```json
{
  "message": "Daftar bahan",
  "data": [
    {
      "id": "<uuid>",
      "name": "Tepung terigu",
      "purchase_unit": "kg",
      "purchase_qty": 1,
      "purchase_price": 12000,
      "price_per_base": 12,
      "category_id": 1,
      "category_name": "Beras, Tepung & Bahan Kering",
      "image_url": null,
      "created_at": "2026-12-01T00:00:00.000Z",
      "updated_at": "2026-12-01T00:00:00.000Z"
    }
  ],
  "meta": {
    "totalRows": 23,
    "totalPages": 3,
    "currentPage": 1,
    "limit": 10
  }
}
```

**Galat:** `400` (`Parameter tidak valid` beserta objek `errors` per field), `401`, `500`.

### 2.3 Tambah Bahan

- **Method:** `POST` · **URL:** `/api/v1/ingredients` · **Token:** ya

**Body**

| Field | Tipe | Wajib | Aturan |
| --- | --- | --- | --- |
| `name` | string | Ya | Maksimal 100 karakter, tanpa karakter kontrol, unik per pengguna (case-insensitive) |
| `purchase_unit` | string | Ya | Salah satu dari `kg`, `gram`, `ons`, `liter`, `ml`, `butir` |
| `purchase_qty` | number | Ya | Lebih dari `0` dan kurang dari `1e9` |
| `purchase_price` | number | Ya | `>= 0` dan kurang dari `1e12` |
| `category_id` | number | Tidak | ID kategori bilangan bulat positif yang ada, atau `null`/kosong bila tanpa kategori |

```json
{
  "name": "Gula pasir",
  "purchase_unit": "kg",
  "purchase_qty": 1,
  "purchase_price": 12000,
  "category_id": 2
}
```

**Respons sukses:** `201 Created`

```json
{
  "message": "Bahan berhasil ditambahkan",
  "data": {
    "id": "<uuid>",
    "name": "Gula pasir",
    "purchase_unit": "kg",
    "purchase_qty": 1,
    "purchase_price": 12000,
    "price_per_base": 12,
    "category_id": 2,
    "category_name": "<nama kategori>",
    "image_url": null,
    "created_at": "2026-12-01T00:00:00.000Z",
    "updated_at": "2026-12-01T00:00:00.000Z"
  }
}
```

`price_per_base` (harga per satuan dasar `gram`, `ml`, atau `butir`) dihitung oleh server. Contoh: `1 kg` Rp12.000 menghasilkan `price_per_base: 12`.

**Galat**

| Status | Kondisi |
| --- | --- |
| 400 | Data tidak valid (`{ message: "Data tidak valid", errors }`). Kategori yang tidak ditemukan (`23503`) juga mengembalikan `400` dengan `errors.category_id` |
| 401 | Token tidak ada atau tidak valid |
| 409 | Nama bahan sudah dipakai oleh bahan lain milik pengguna yang sama (`{ message: "Nama bahan sudah ada" }`) |
| 500 | Kesalahan server |

### 2.4 Ubah Bahan

- **Method:** `PUT` · **URL:** `/api/v1/ingredients/:id` · **Token:** ya
- **Body:** sama dengan 2.3.
- **Respons sukses:** `200 OK` (`{ message: "Bahan berhasil diperbarui", data: <objek bahan> }`).
- **Galat:** `400`, `401`, `404` (ID bukan UUID, tidak ditemukan, atau milik pengguna lain), `409` (nama ganda), `500`.

Riwayat harga (`ingredient_price_history`) hanya bertambah bila `purchase_unit`, `purchase_qty`, atau `purchase_price` berubah. Mengubah nama atau kategori saja tidak menambah entri riwayat.

### 2.5 Hapus Bahan

- **Method:** `DELETE` · **URL:** `/api/v1/ingredients/:id` · **Token:** ya
- **Respons sukses:** `200 OK` (`{ "message": "Bahan berhasil dihapus" }`).
- **Galat:** `401`, `404` (`Bahan tidak ditemukan`), `409` (`Bahan masih dipakai dalam resep`, dari penanganan galat PostgreSQL `23503`), `500`.

Gambar bahan (`image_url`) ikut dihapus dari penyimpanan cloud setelah penghapusan berhasil.

### 2.6 Riwayat Harga

- **Method:** `GET` · **URL:** `/api/v1/ingredients/:id/history` · **Token:** ya

**Respons sukses:** `200 OK` (diurutkan dari yang terbaru: `ORDER BY recorded_at DESC, id`)

```json
{
  "message": "Riwayat harga bahan",
  "data": [
    {
      "id": "<uuid>",
      "purchase_unit": "kg",
      "purchase_qty": 1,
      "purchase_price": 12000,
      "price_per_base": 12,
      "recorded_at": "2026-12-01T00:00:00.000Z"
    }
  ]
}
```

**Galat:** `401`, `404` (`Bahan tidak ditemukan`), `500`.

### 2.7 Unggah Gambar Bahan

- **Method:** `POST` · **URL:** `/api/v1/ingredients/:id/image` · **Token:** ya
- **Body:** `multipart/form-data`, nama field `image`, maksimal 2 MB, tipe `image/jpeg`, `image/png`, atau `image/webp`.

**Respons sukses:** `200 OK` (`{ message: "Gambar berhasil diunggah", data: <objek bahan dengan image_url baru> }`).

**Galat**

| Status | Kondisi |
| --- | --- |
| 400 | Tidak ada berkas, tipe MIME bukan JPEG/PNG/WebP, atau signature isi berkas tidak cocok dengan gambar yang valid |
| 401 | Token tidak ada atau tidak valid |
| 404 | Bahan tidak ada atau milik pengguna lain |
| 413 | Ukuran berkas melebihi 2 MB |
| 500 | Gagal menyimpan ke penyimpanan. Alamat gambar di basis data tidak berubah |

Berkas ditampung di memori, diunggah ke penyimpanan cloud, dan hanya URL publiknya yang disimpan. Gambar lama dihapus setelah gambar baru berhasil tersimpan.

---

## 3. Dasbor

### 3.1 Ringkasan Dasbor

- **Method:** `GET` · **URL:** `/api/v1/dashboard/summary` · **Token:** ya

**Respons sukses:** `200 OK`

```json
{
  "message": "Ringkasan dasbor",
  "data": {
    "totalIngredients": 5,
    "totalValue": 125000,
    "byCategory": [
      { "category": "Beras, Tepung & Bahan Kering", "count": 3 }
    ]
  }
}
```

`totalValue` adalah total `purchase_price` seluruh bahan milik pengguna. `byCategory` diurutkan berdasarkan `count DESC` dan hanya menghitung bahan yang memiliki kategori (`JOIN categories`).

**Galat:** `401`, `500`.

---

## 4. Produk

Semua endpoint pada bagian ini wajib memakai token (`verifyToken`). Nilai `hpp` dihitung di server dengan rumus:
`Math.round((sum(qty * price_per_base) + gas_cost + labor_cost) * (1 + waste_percent / 100))`.

### 4.1 Daftar Produk

- **Method:** `GET` · **URL:** `/api/v1/products` · **Token:** ya

Mengembalikan maksimal 100 produk milik pengguna, diurutkan berdasarkan `lower(name)`.

**Respons sukses:** `200 OK`

```json
{
  "message": "Daftar produk",
  "data": [
    {
      "id": "<uuid>",
      "name": "Roti Tawar",
      "gas_cost": 5000,
      "labor_cost": 10000,
      "waste_percent": 5,
      "margin_percent": 30,
      "hpp": 28350,
      "ingredients": [
        {
          "ingredient_id": "<uuid>",
          "name": "Tepung terigu",
          "purchase_unit": "kg",
          "qty": 1000,
          "price_per_base": 12
        }
      ]
    }
  ]
}
```

**Galat:** `401`, `500`.

### 4.2 Tambah Produk

- **Method:** `POST` · **URL:** `/api/v1/products` · **Token:** ya

**Body**

| Field | Tipe | Wajib | Aturan |
| --- | --- | --- | --- |
| `name` | string | Ya | Maksimal 100 karakter, tanpa karakter kontrol |
| `gas_cost` | number | Tidak | `0` sampai `1e9` (bawaan `0`) |
| `labor_cost` | number | Tidak | `0` sampai `1e9` (bawaan `0`) |
| `waste_percent` | number | Tidak | `0` sampai `30` (bawaan `0`) |
| `margin_percent` | number | Tidak | `0` sampai `80` (bawaan `0`) |
| `ingredients` | array | Ya | 1 sampai 50 item unik: `{ ingredient_id: "<uuid>", qty: > 0 && < 1e9 }` milik pengguna |

```json
{
  "name": "Roti Tawar",
  "gas_cost": 5000,
  "labor_cost": 10000,
  "waste_percent": 5,
  "margin_percent": 30,
  "ingredients": [
    { "ingredient_id": "<uuid>", "qty": 1000 }
  ]
}
```

**Respons sukses:** `201 Created` (`{ message: "Produk dibuat", data: <objek produk> }`).

**Galat:**
- `400`: `{ message: "Input tidak valid", errors }` (termasuk bila ada `ingredient_id` yang tidak ditemukan / bukan milik pengguna: `errors.ingredients`).
- `401`, `500`.

### 4.3 Ubah Produk

- **Method:** `PUT` · **URL:** `/api/v1/products/:id` · **Token:** ya
- **Body:** sama dengan 4.2 (mengganti seluruh daftar `product_ingredients` produk terkait).
- **Respons sukses:** `200 OK` (`{ message: "Produk diperbarui", data: <objek produk> }`).
- **Galat:** `400`, `401`, `404` (`Produk tidak ditemukan`), `500`.

### 4.4 Hapus Produk

- **Method:** `DELETE` · **URL:** `/api/v1/products/:id` · **Token:** ya
- **Respons sukses:** `200 OK` (`{ "message": "Produk dihapus" }`).
- **Galat:** `401`, `404` (`Produk tidak ditemukan`), `500`.

---

## 5. Kas

Semua endpoint pada bagian ini wajib memakai token (`verifyToken`).

### 5.1 Daftar dan Ringkasan Kas Bulanan

- **Method:** `GET` · **URL:** `/api/v1/cash?month=YYYY-MM` · **Token:** ya

Query `month` bersifat opsional (bawaan: bulan berjalan format `YYYY-MM`). Maksimal 500 entri dikembalikan, diurutkan `entry_date DESC, created_at DESC`.

**Respons sukses:** `200 OK`

```json
{
  "message": "Buku kas",
  "data": {
    "month": "2026-12",
    "summary": { "totalIn": 500000, "totalOut": 150000, "balance": 350000 },
    "daily": [
      { "date": "2026-12-01", "in": 500000, "out": 150000 }
    ],
    "byCategory": [
      { "category": "Bahan baku", "total": 150000 }
    ],
    "entries": [
      {
        "id": "<uuid>",
        "entry_date": "2026-12-01",
        "type": "masuk",
        "category": "Penjualan",
        "amount": 500000,
        "note": "Penjualan pagi"
      }
    ]
  }
}
```

`byCategory` hanya menjumlahkan transaksi bertipe `keluar`, diurutkan dari total terbesar.

**Galat:** `400` (`Format bulan harus YYYY-MM`), `401`, `500`.

### 5.2 Tambah Transaksi Kas

- **Method:** `POST` · **URL:** `/api/v1/cash` · **Token:** ya

**Body**

| Field | Tipe | Wajib | Aturan |
| --- | --- | --- | --- |
| `type` | string | Ya | `masuk` atau `keluar` |
| `category` | string | Ya | Untuk `masuk`: `Penjualan`, `Modal`, `Pemasukan lain`. Untuk `keluar`: `Bahan baku`, `Operasional`, `Gaji`, `Peralatan`, `Pengeluaran lain` |
| `entry_date` | string | Ya | Format `YYYY-MM-DD` yang valid |
| `amount` | number | Ya | Lebih dari `0` dan kurang dari `1e12` |
| `note` | string | Tidak | Maksimal 200 karakter, tanpa karakter kontrol |

```json
{
  "entry_date": "2026-12-01",
  "type": "keluar",
  "category": "Bahan baku",
  "amount": 150000,
  "note": "Belanja tepung"
}
```

**Respons sukses:** `201 Created` (`{ "message": "Transaksi dicatat", "data": { "id": "<uuid>" } }`).

**Galat:** `400` (`Input tidak valid` beserta `errors`), `401`, `500`.

### 5.3 Ubah Transaksi Kas

- **Method:** `PUT` · **URL:** `/api/v1/cash/:id` · **Token:** ya
- **Body:** sama dengan 5.2.
- **Respons sukses:** `200 OK` (`{ "message": "Transaksi diperbarui", "data": { "id": "<uuid>" } }`).
- **Galat:** `400`, `401`, `404` (`Transaksi tidak ditemukan`), `500`.

### 5.4 Hapus Transaksi Kas

- **Method:** `DELETE` · **URL:** `/api/v1/cash/:id` · **Token:** ya
- **Respons sukses:** `200 OK` (`{ "message": "Transaksi dihapus" }`).
- **Galat:** `401`, `404` (`Transaksi tidak ditemukan`), `500`.

---

## 6. Pengaturan Usaha

Semua endpoint pada bagian ini wajib memakai token (`verifyToken`).

### 6.1 Ambil Pengaturan Usaha

- **Method:** `GET` · **URL:** `/api/v1/settings` · **Token:** ya

Bila pengguna belum pernah menyimpan pengaturan, server mengembalikan nilai bawaan.

**Respons sukses:** `200 OK`

```json
{
  "message": "Pengaturan",
  "data": {
    "business_name": "",
    "culinary_category": "",
    "whatsapp": "",
    "address": "",
    "default_gas": 0,
    "default_labor": 0,
    "default_waste": 5,
    "default_margin": 30,
    "fee_shopee": 25,
    "fee_gofood": 20
  }
}
```

**Galat:** `401`, `500`.

### 6.2 Simpan Pengaturan Usaha

- **Method:** `PUT` · **URL:** `/api/v1/settings` · **Token:** ya

**Body**

| Field | Tipe | Wajib | Aturan |
| --- | --- | --- | --- |
| `business_name` | string | Tidak | Maksimal 100 karakter, tanpa karakter kontrol |
| `culinary_category` | string | Tidak | Maksimal 60 karakter, tanpa karakter kontrol |
| `whatsapp` | string | Tidak | Maksimal 20 karakter; bila diisi harus 8–15 digit angka (`^[0-9]{8,15}$`) |
| `address` | string | Tidak | Maksimal 300 karakter, tanpa karakter kontrol |
| `default_gas` | number | Ya | `0` sampai `1e9` |
| `default_labor` | number | Ya | `0` sampai `1e9` |
| `default_waste` | number | Ya | `0` sampai `30` |
| `default_margin` | number | Ya | `0` sampai `80` |
| `fee_shopee` | number | Ya | `0` sampai `50` |
| `fee_gofood` | number | Ya | `0` sampai `50` |

**Respons sukses:** `200 OK` (`{ "message": "Pengaturan disimpan", "data": <objek pengaturan> }`).

**Galat:** `400` (`Input tidak valid` beserta `errors`), `401`, `500`.

---

## 7. Forum

Semua endpoint pada bagian ini wajib memakai token (`verifyToken`).

### 7.1 Daftar Topik

- **Method:** `GET` · **URL:** `/api/v1/forum?page=1` · **Token:** ya

Pagination tetap `limit = 10` per halaman (`page` minimal 1), diurutkan dari topik terbaru (`created_at DESC`).

**Respons sukses:** `200 OK`

```json
{
  "message": "Daftar topik",
  "data": [
    {
      "id": "<uuid>",
      "title": "Tips tekan biaya gas",
      "preview": "Bagaimana cara kalian mengatur...",
      "created_at": "2026-12-01T00:00:00.000Z",
      "author": "Budi",
      "mine": true,
      "replies": 2
    }
  ],
  "meta": { "totalRows": 12, "totalPages": 2, "currentPage": 1, "limit": 10 }
}
```

**Galat:** `401`, `429`, `500`.

### 7.2 Buat Topik

- **Method:** `POST` · **URL:** `/api/v1/forum` · **Token:** ya

**Body:** `{ "title": string (1..120), "body": string (1..2000) }` (baris baru diizinkan, karakter kontrol lain ditolak).

**Respons sukses:** `201 Created` (`{ "message": "Topik dibuat", "data": { "id": "<uuid>" } }`).

**Galat:** `400` (`Input tidak valid` beserta `errors`), `401`, `429`, `500`.

### 7.3 Detail Topik

- **Method:** `GET` · **URL:** `/api/v1/forum/:id` · **Token:** ya

Mengembalikan detail topik beserta maksimal 200 balasan terurut dari terlama (`created_at ASC`).

**Respons sukses:** `200 OK`

```json
{
  "message": "Topik",
  "data": {
    "id": "<uuid>",
    "title": "Tips tekan biaya gas",
    "body": "Isi lengkap topik...",
    "created_at": "2026-12-01T00:00:00.000Z",
    "author": "Budi",
    "mine": true,
    "replies": [
      {
        "id": "<uuid>",
        "body": "Gunakan regulator tekanan rendah...",
        "created_at": "2026-12-01T01:00:00.000Z",
        "author": "Siti",
        "mine": false
      }
    ]
  }
}
```

**Galat:** `401`, `404` (`Topik tidak ditemukan`), `429`, `500`.

### 7.4 Hapus Topik

- **Method:** `DELETE` · **URL:** `/api/v1/forum/:id` · **Token:** ya
- Hanya pemilik topik yang dapat menghapus (`user_id = req.user.id`).
- **Respons sukses:** `200 OK` (`{ "message": "Topik dihapus" }`).
- **Galat:** `401`, `404` (`Topik tidak ditemukan`), `429`, `500`.

### 7.5 Tambah Balasan

- **Method:** `POST` · **URL:** `/api/v1/forum/:id/replies` · **Token:** ya
- **Body:** `{ "body": string (1..1000) }` (baris baru diizinkan).
- **Respons sukses:** `201 Created` (`{ "message": "Balasan dikirim", "data": { "id": "<uuid>" } }`).
- **Galat:** `400`, `401`, `404` (`Topik tidak ditemukan`), `429`, `500`.

### 7.6 Hapus Balasan

- **Method:** `DELETE` · **URL:** `/api/v1/forum/:id/replies/:replyId` · **Token:** ya
- Hanya pemilik balasan yang dapat menghapus (`user_id = req.user.id`).
- **Respons sukses:** `200 OK` (`{ "message": "Balasan dihapus" }`).
- **Galat:** `401`, `404` (`Topik tidak ditemukan` bila UUID tidak valid, atau `Balasan tidak ditemukan`), `429`, `500`.

---

## 8. Akun

Semua endpoint pada bagian ini wajib memakai token (`verifyToken`). Data profil tidak pernah menyertakan `password`.

### 8.1 Profil Saya

- **Method:** `GET` · **URL:** `/api/v1/account` · **Token:** ya

**Respons sukses:** `200 OK`

```json
{
  "message": "Akun",
  "data": {
    "id": "<uuid>",
    "name": "Uji Tiga",
    "email": "uji3@example.com",
    "avatar_url": null
  }
}
```

**Galat:** `401`, `404` (`Akun tidak ditemukan`), `429`, `500`.

### 8.2 Ubah Profil

- **Method:** `PUT` · **URL:** `/api/v1/account` · **Token:** ya

**Body**

| Field | Tipe | Wajib | Aturan |
| --- | --- | --- | --- |
| `name` | string | Ya | Maksimal 60 karakter, tanpa karakter kontrol |
| `email` | string | Ya | Maksimal 100 karakter, format email valid |
| `current_password` | string | Ya bila `email` berubah | Password saat ini untuk verifikasi pergantian email |

**Respons sukses:** `200 OK` (`{ "message": "Akun diperbarui", "data": { id, name, email, avatar_url } }`).

**Galat:**
- `400`: `{ message: "Input tidak valid", errors }` — termasuk bila `current_password` salah saat mengganti email (`400`, bukan `401`, agar klien tidak melakukan logout otomatis).
- `401`, `404`, `409` (`Email sudah dipakai`), `429`, `500`.

### 8.3 Ubah Password

- **Method:** `PUT` · **URL:** `/api/v1/account/password` · **Token:** ya

**Body**

| Field | Tipe | Wajib | Aturan |
| --- | --- | --- | --- |
| `current_password` | string | Ya | Tidak boleh kosong |
| `new_password` | string | Ya | 8 sampai 72 karakter dan harus berbeda dari `current_password` |

**Respons sukses:** `200 OK` (`{ "message": "Password diubah" }`).

**Galat:** `400` (`Input tidak valid` beserta `errors` termasuk bila `current_password` salah), `401`, `404`, `429`, `500`.

### 8.4 Unggah Foto Profil

- **Method:** `POST` · **URL:** `/api/v1/account/avatar` · **Token:** ya
- **Body:** `multipart/form-data`, nama field `image`, maksimal 2 MB, tipe `image/jpeg`, `image/png`, atau `image/webp`.

**Respons sukses:** `200 OK` (`{ "message": "Foto profil diperbarui", "data": { id, name, email, avatar_url } }`).

**Galat:** `400` (berkas kosong / format bukan gambar valid), `401`, `404`, `413` (lebih dari 2 MB), `429`, `500`.

### 8.5 Hapus Foto Profil

- **Method:** `DELETE` · **URL:** `/api/v1/account/avatar` · **Token:** ya
- **Respons sukses:** `200 OK` (`{ "message": "Foto profil dihapus", "data": { id, name, email, avatar_url: null } }`).
- **Galat:** `401`, `404`, `429`, `500`.

---

## 9. Chat

Semua endpoint pada bagian ini wajib memakai token (`verifyToken`). Pesan dengan `hidden = true` tidak pernah ditampilkan.

### 9.1 Ambil Pesan Chat

- **Method:** `GET` · **URL:** `/api/v1/chat?after=<ISO8601>` · **Token:** ya

Parameter `after` opsional (ISO timestamp). Mengembalikan maksimal 50 pesan terbaru yang tidak disembunyikan, diurutkan kronologis dari terlama ke terbaru.

**Respons sukses:** `200 OK`

```json
{
  "message": "Chat",
  "data": [
    {
      "id": "<uuid>",
      "body": "Halo semuanya",
      "created_at": "2026-12-01T00:00:00.000Z",
      "author": "Budi",
      "mine": false
    }
  ]
}
```

**Galat:** `400` (`Parameter after tidak valid`), `401`, `500`.

### 9.2 Kirim Pesan Chat

- **Method:** `POST` · **URL:** `/api/v1/chat` · **Token:** ya
- **Body:** `{ "body": string (1..500) }` (baris baru diizinkan, karakter kontrol lain ditolak).

**Respons sukses:** `201 Created` (`{ "message": "Terkirim", "data": { "id": "<uuid>" } }`).

**Galat:** `400` (`Input tidak valid`), `401`, `403` (`Anda sedang dibisukan oleh admin` bila `muted_until > now()`), `429`, `500`.

### 9.3 Laporkan Pesan Chat

- **Method:** `POST` · **URL:** `/api/v1/chat/:id/report` · **Token:** ya
- **Body:** `{ "reason": string (opsional, maksimal 200 karakter) }`.

Laporan duplikat oleh pelapor yang sama pada pesan yang sama diabaikan secara aman (`ON CONFLICT DO NOTHING`).

**Respons sukses:** `201 Created` (`{ "message": "Laporan diterima" }`).

**Galat:** `400` (`Input tidak valid` atau `Tidak bisa melaporkan pesan sendiri`), `401`, `404` (`Pesan tidak ditemukan`), `429`, `500`.

---

## 10. Admin

Semua endpoint pada bagian ini memakai `verifyToken` dan `requireRole('admin', 'super_admin')`. Peran dibaca dari basis data, bukan dari klaim token. Pengguna biasa menerima `403` (`Akses ditolak`). Admin tidak dapat menindak dirinya sendiri maupun admin lain; hanya `super_admin` yang dapat menindak admin. Setiap aksi moderasi dicatat ke `audit_log`.

### 10.1 Daftar Laporan Chat

- **Method:** `GET` · **URL:** `/api/v1/admin/reports` · **Token:** ya (`admin` / `super_admin`)

Mengembalikan maksimal 100 pesan yang memiliki laporan belum ditangani (`resolved = false`), dikelompokkan per pesan dan diurutkan dari laporan terbaru.

**Respons sukses:** `200 OK`

```json
{
  "message": "Laporan",
  "data": [
    {
      "message_id": "<uuid>",
      "body": "Pesan bermasalah",
      "hidden": false,
      "created_at": "2026-12-01T00:00:00.000Z",
      "author_id": "<uuid>",
      "author": "User X",
      "reports": 2,
      "last_report": "2026-12-01T01:00:00.000Z"
    }
  ]
}
```

**Galat:** `401`, `403`, `500`.

### 10.2 Sembunyikan atau Pulihkan Pesan Chat

- **Method:** `PATCH` · **URL:** `/api/v1/admin/chat/:id/hide` · **Token:** ya (`admin` / `super_admin`)
- **Body:** `{ "hidden": boolean }` (`false` memulihkan pesan; selain `false` dianggap `true` untuk menyembunyikan dan menandai laporan terkait `resolved = true`).
- **Respons sukses:** `200 OK` (`{ "message": "Pesan disembunyikan" }` atau `{ "message": "Pesan dipulihkan" }`).
- **Galat:** `401`, `403`, `404` (`Pesan tidak ditemukan`), `500`.

### 10.3 Bisukan atau Cabut Bisu Pengguna

- **Method:** `PATCH` · **URL:** `/api/v1/admin/users/:id/mute` · **Token:** ya (`admin` / `super_admin`)
- **Body:** `{ "hours": integer (0..720) }` (`0` mencabut status bisu).
- **Respons sukses:** `200 OK` (`{ "message": "Pengguna dibisukan" }` atau `{ "message": "Bisu dicabut" }`).
- **Galat:** `400` (`Input tidak valid` dengan `errors.hours`, atau `Tidak bisa menindak akun sendiri`), `401`, `403` (`Akses ditolak` / `Hanya super admin yang dapat menindak admin`), `404` (`Pengguna tidak ditemukan`), `500`.

### 10.4 Blokir atau Aktifkan Akun Pengguna

- **Method:** `PATCH` · **URL:** `/api/v1/admin/users/:id/active` · **Token:** ya (`admin` / `super_admin`)
- **Body:** `{ "active": boolean }` (`true` mengaktifkan, `false` memblokir akun).
- **Respons sukses:** `200 OK` (`{ "message": "Akun diaktifkan" }` atau `{ "message": "Akun diblokir" }`).
- **Galat:** `400` (`Input tidak valid` dengan `errors.active`, atau `Tidak bisa menindak akun sendiri`), `401`, `403`, `404` (`Pengguna tidak ditemukan`), `500`.

---

## 11. Kesehatan

### 11.1 Health Check

- **Method:** `GET` · **URL:** `/api/v1/health` · **Autentikasi:** tidak diperlukan

**Respons sukses:** `200 OK`

```json
{ "status": "ok", "commit": "a1b2c3d" }
```

`commit` berisi tujuh karakter pertama SHA komit yang sedang berjalan (`VERCEL_GIT_COMMIT_SHA`), atau `"dev"` bila variabel lingkungan tersebut tidak tersedia.

---

## 12. Batas Laju

| Rute | Batas | Lokasi |
| --- | --- | --- |
| `/api/v1/auth/*` | 50 permintaan per 15 menit per IP | `app.js` |
| `/api/v1/auth/verify-email`, `/api/v1/auth/resend-code` | 10 permintaan per 15 menit per IP (dilewati saat `NODE_ENV=test`) | `authRoutes.js` |
| `/api/v1/forum` | 60 permintaan per menit per IP | `app.js` |
| `/api/v1/account` | 100 permintaan per 15 menit per IP | `app.js` |
| `/api/v1/chat` (`POST`) | 20 permintaan per menit per IP | `chatRoutes.js` |
| `/api/v1/chat/:id/report` (`POST`) | 10 permintaan per menit per IP | `chatRoutes.js` |

---

## 13. Kode Status Ringkas

| Status | Arti |
| --- | --- |
| `200` | Berhasil |
| `201` | Dibuat |
| `400` | Input tidak valid |
| `401` | Tidak terautentikasi atau kredensial salah |
| `403` | Tidak berizin, akun dinonaktifkan, dibisukan, atau email belum diverifikasi |
| `404` | Sumber tidak ditemukan |
| `409` | Konflik data (duplikat atau masih dipakai) |
| `413` | Ukuran berkas atau payload terlalu besar |
| `429` | Batas laju terlampaui |
| `500` | Kesalahan server |
