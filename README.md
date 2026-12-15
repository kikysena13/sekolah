<p align="center">
  <img src="./readme-hero.svg" alt="Sistem Informasi Manajemen Sekolah — Belajar, bertumbuh, berprestasi" width="100%" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/React-19-149eca?logo=react&logoColor=white" alt="React 19" />
  <img src="https://img.shields.io/badge/TypeScript-5.9-3178c6?logo=typescript&logoColor=white" alt="TypeScript 5.9" />
  <img src="https://img.shields.io/badge/Vite-8-646cff?logo=vite&logoColor=white" alt="Vite 8" />
  <img src="https://img.shields.io/badge/Express-5-111111?logo=express&logoColor=white" alt="Express 5" />
  <img src="https://img.shields.io/badge/MySQL-schema-4479a1?logo=mysql&logoColor=white" alt="MySQL schema" />
</p>

<p align="center">
  Portal informasi sekolah dan fondasi sistem manajemen sekolah dalam satu proyek.
</p>

## Tentang proyek

Proyek ini berisi portal publik sekolah, antarmuka autentikasi awal, API Express, dan rancangan skema basis data untuk pengembangan sistem manajemen sekolah.

> **Status saat ini:** pendaftaran akun orang tua/wali sudah tersambung ke API dan MySQL. Login, pemulihan kata sandi, CRUD manajemen sekolah, dan autentikasi sesi belum diimplementasikan.

## Yang tersedia

- **Portal publik:** beranda, profil sekolah, program, fasilitas, berita, dan informasi pendaftaran.
- **Antarmuka akun:** pendaftaran akun orang tua/wali, halaman masuk, dan pemulihan kata sandi.
- **Backend dasar:** endpoint `GET /` dan `GET /api/health`.
- **Pendaftaran akun:** `POST /api/auth/register` menyimpan akun dengan hash kata sandi scrypt dan role terbatas `guardian`.
- **Rancangan database:** tabel akun/role, data guru dan siswa, tahun ajaran, kelas, penempatan, absensi, notifikasi, audit, serta laboratorium, inventaris, peminjaman, pengembalian, dan jadwal.
- **Tampilan responsif:** navigasi publik menyesuaikan layar kecil.

## Teknologi

| Bagian | Teknologi |
| --- | --- |
| Frontend | React 19, TypeScript, Vite 8, React Router |
| Ikon | Lucide React |
| Backend | Node.js, Express 5, TypeScript |
| Database | MySQL — skema tersedia di `database.sql`; belum terhubung ke API |

## Mulai menjalankan

Pastikan Node.js dan npm tersedia.

### Frontend

Buka terminal di folder proyek:

```powershell
cd frontend
npm install
npm run dev
```

Buka alamat yang ditampilkan Vite, biasanya `http://localhost:5173`.

### Backend

Buka terminal kedua:

```powershell
cd backend
npm install
Copy-Item .env.example .env
# Sesuaikan DB_HOST, DB_USER, DB_PASSWORD, dan DB_NAME di .env
npm run dev
```

Server berjalan di `http://localhost:3000` secara default. Endpoint pemeriksaan:

```text
GET http://localhost:3000/
GET http://localhost:3000/api/health
POST http://localhost:3000/api/auth/register
```

Siapkan database terlebih dahulu dengan menjalankan `database.sql`, termasuk untuk menambahkan role `guardian` pada instalasi lama. Variabel koneksi database dan `PORT` diatur melalui `backend/.env`; berkas `.env` jangan dibagikan atau dimasukkan ke Git.

## Database

Skema awal ada di [`database.sql`](./database.sql). Jalankan melalui MySQL client atau fitur **Import** di phpMyAdmin. Skrip membuat database `db_sekolah_sd1natar`, tabel referensi awal, dan view ringkasan.

**Kebutuhan:** MySQL 8.0.16 atau lebih baru agar `CHECK` constraint ditegakkan. Skema menggunakan `utf8mb4_unicode_ci` supaya kompatibel dengan lebih banyak instalasi MySQL/MariaDB.

Bagian yang dinormalisasi meliputi:

- data referensi dan status di tabel terpisah;
- relasi banyak-ke-banyak menggunakan tabel penghubung;
- absensi dan peminjaman menggunakan pemisahan catatan induk dan detail;
- saldo inventaris dan ringkasan laporan dihitung dari transaksi, bukan disimpan sebagai angka duplikat.

Backend menggunakan tabel `users` dan `user_roles` untuk pendaftaran. Pendaftaran publik hanya membuat akun dengan role `guardian`; role `admin`, `teacher`, dan `lab_officer` tidak dapat dipilih melalui form. Untuk instalasi lama, jalankan kembali pernyataan `INSERT IGNORE INTO roles` terkait di `database.sql` atau jalankan seluruh skrip skema.

## Perintah frontend

Jalankan dari folder `frontend`:

```powershell
npm run build
npm run lint
npm run preview
```

## Struktur proyek

```text
.
├── backend/
│   └── src/server.ts       # API Express
├── frontend/
│   └── src/
│       ├── App.tsx         # Rute dan halaman React
│       ├── App.css         # Gaya halaman
│       └── assets/         # Gambar portal
├── database.sql            # Skema MySQL dan view
├── readme-hero.svg         # Banner animasi README
└── README.md
```

## Rute frontend saat ini

| Rute | Halaman |
| --- | --- |
| `/` | Portal informasi publik |
| `/login` | Form masuk (belum terhubung) |
| `/register` | Pendaftaran akun orang tua/wali |
| `/forgot-password` | Form pemulihan akun demo |
| Rute lainnya | Kembali menampilkan portal publik |

## Catatan pengembangan

- Form masuk dan pemulihan belum mengirim permintaan ke backend.
- API pendaftaran terhubung ke MySQL, tetapi autentikasi sesi dan otorisasi belum tersedia.
- Endpoint CRUD dan modul dashboard admin/guru serta operasional laboratorium masih memerlukan implementasi backend dan UI aplikasi.
- Modul dashboard admin/guru dan operasional laboratorium masih memerlukan implementasi backend serta UI aplikasi.
