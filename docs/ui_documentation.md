## Desain

- Wireframe dan mockup UI (Figma): [lihat desain](https://www.figma.com/design/Sz3p4p0JdVHCmQRUR9rYzp/projek-aplikasi-web-softdev?node-id=0-1&t=BTKndcFteQyZnvaN-1)

### Aturan validasi form bahan

| Isian | Aturan | Pesan galat |
|---|---|---|
| Nama bahan | Wajib, maksimal 100 karakter | Nama bahan wajib diisi; Nama bahan maksimal 100 karakter |
| Satuan | Wajib dipilih (kg, gram, ons, liter, ml, butir) | Satuan wajib dipilih |
| Jumlah | Wajib, angka lebih dari 0, boleh desimal dengan koma atau titik | Jumlah beli wajib diisi; Jumlah beli harus berupa angka; Jumlah beli harus lebih dari 0 |
| Harga | Wajib, angka bulat tanpa titik dan koma | Harga beli wajib diisi; Harga diisi angka saja, tanpa titik atau koma |

Aturan di atas diuji pada `ingredientValidation.test.js`. Pesan galat harus disalin persis dari `client/src/utils/ingredientValidation.js` dan dicek di layar sebelum dokumen dikumpulkan.

### Alur halaman

- Halaman **Bahan** hanya bisa dibuka setelah login. Pengguna yang belum login diarahkan ke halaman masuk (`ProtectedRoute`).
- Halaman masuk dan daftar memakai `AuthLayout` dan `AuthField`. Komponen `FormInput` tidak lagi dipakai di sana.

### Fitur halaman Bahan

- **Pencarian:** permintaan ke server ditunda 400 ms setelah pengguna berhenti mengetik. Pencarian tidak membedakan huruf besar dan kecil.
- **Filter kategori:** lebih dari satu kategori boleh dipilih sekaligus.
- **Paginasi:** 10 bahan per halaman, dengan tombol Sebelumnya, nomor halaman, dan Berikutnya.
- **Formulir:** pilihan kategori dan unggah gambar.

### Aturan gambar

- Ukuran maksimal 2 MB. Format hanya JPEG, PNG, dan WebP.
- Klien memeriksa gambar sebagai pemberitahuan cepat. Server memeriksa ulang, termasuk isi berkasnya.

### Pesan galat baru

| Kondisi | Pesan |
|---|---|
| Format gambar tidak didukung | Gambar harus berformat JPEG, PNG, atau WebP |
| Ukuran gambar lebih dari 2 MB | Ukuran gambar maksimal 2 MB |
| Pencarian atau filter tanpa hasil | Tidak ada bahan yang cocok dengan pencarian atau filter ini |
| Bahan tersimpan, tetapi gambar gagal diunggah | Bahan tersimpan, tetapi gambar gagal diunggah: [pesan dari server] |

Pesan pada baris terakhir belum lengkap dalam catatan ini. Salin teks persisnya dari layar atau dari kode sebelum dokumen dikumpulkan.