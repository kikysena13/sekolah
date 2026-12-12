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

> **Status saat ini:** halaman publik, autentikasi demo, dashboard Administrator, daftar modul Administrator, dashboard Guru, input absensi Guru, dashboard Petugas Laboratorium, dan layar shared tersedia. Backend baru menyediakan endpoint informasi dan pemeriksaan kesehatan; autentikasi sungguhan, CRUD, serta koneksi backend ke MySQL belum diimplementasikan.

## Yang tersedia

- **Portal publik:** beranda, profil sekolah, program, fasilitas, berita, dan informasi pendaftaran.
- **Antarmuka akun:** halaman masuk dan lupa kata sandi dengan pesan status demo.
- **Aplikasi internal:** dashboard dan alur awal untuk Administrator, Guru, serta Petugas Laboratorium.
- **Backend dasar:** endpoint `GET /` dan `GET /api/health`.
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
npm run dev
```

Server berjalan di `http://localhost:3000` secara default. Endpoint pemeriksaan:

```text
GET http://localhost:3000/
GET http://localhost:3000/api/health
```

Backend saat ini belum menggunakan koneksi database. Variabel `PORT` dapat diatur melalui `backend/.env`; jika tidak diatur, port `3000` digunakan. Jangan memasukkan kredensial atau rahasia ke README.

## Akun demo

Semua akun demo menggunakan kata sandi `demo123`.

| Peran | Email |
| --- | --- |
| Administrator | `admin@sekolah.test` |
| Guru | `guru@sekolah.test` |
| Petugas Laboratorium | `lab@sekolah.test` |

Siapkan database dan akun demo dengan perintah:

```powershell
cd backend
npm run db:seed
```

## Database

Skema awal ada di [`database.sql`](./database.sql). Jalankan melalui MySQL client atau fitur **Import** di phpMyAdmin. Skrip membuat database `db_sekolah_sd1natar`, tabel referensi awal, dan view ringkasan.

**Kebutuhan:** MySQL 8.0.16 atau lebih baru agar `CHECK` constraint ditegakkan. Skema menggunakan `utf8mb4_unicode_ci` supaya kompatibel dengan lebih banyak instalasi MySQL/MariaDB.

Bagian yang dinormalisasi meliputi:

- data referensi dan status di tabel terpisah;
- relasi banyak-ke-banyak menggunakan tabel penghubung;
- absensi dan peminjaman menggunakan pemisahan catatan induk dan detail;
- saldo inventaris dan ringkasan laporan dihitung dari transaksi, bukan disimpan sebagai angka duplikat.

Skrip database ini merupakan fondasi skema; backend belum membuat koneksi atau menjalankan query ke database.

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
| `/login` | Form masuk demo |
| `/forgot-password` | Form pemulihan akun demo |
| `/admin/dashboard` | Dashboard Administrator |
| `/admin/students`, `/admin/teachers`, `/admin/classes` | Daftar data Administrator |
| `/admin/academic-years`, `/admin/placements` | Tahun ajaran dan penempatan siswa |
| `/admin/monitoring`, `/admin/reports`, `/admin/users` | Monitoring, laporan, dan pengguna |
| `/teacher/dashboard`, `/teacher/attendance` | Dashboard dan input absensi Guru |
| `/laboratory/dashboard` | Dashboard dasar Petugas Laboratorium |
| `/shared/notifications`, `/shared/profile`, `/shared/settings` | Halaman shared |

## Catatan pengembangan

- Form masuk dan pemulihan belum mengirim permintaan ke backend.
- API belum menyediakan autentikasi, otorisasi role, atau endpoint CRUD.
- Skema MySQL belum dihubungkan ke server Express.
- Modul dashboard admin/guru dan operasional laboratorium masih memerlukan implementasi backend serta UI aplikasi.

