
import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import { randomBytes, scrypt as scryptCallback } from "node:crypto";
import { createPool, type PoolConnection, type RowDataPacket, type ResultSetHeader } from "mysql2/promise";

dotenv.config();

const app = express();
const PORT = Number(process.env.PORT) || 3000;
const databaseConfigured = Boolean(process.env.DB_HOST && process.env.DB_USER && process.env.DB_NAME);
const database = databaseConfigured
  ? createPool({
      host: process.env.DB_HOST,
      user: process.env.DB_USER,
      password: process.env.DB_PASSWORD ?? "",
      database: process.env.DB_NAME,
      waitForConnections: true,
      connectionLimit: 10,
    })
  : null;

function hashPassword(password: string): Promise<string> {
  const salt = randomBytes(16)
  return new Promise((resolve, reject) => {
    scryptCallback(password, salt, 64, (error, derivedKey) => {
      if (error) {
        reject(error)
        return
      }
      resolve(`scrypt$${salt.toString("hex")}$${derivedKey.toString("hex")}`)
    })
  })
}

function getErrorCode(error: unknown): string | undefined {
  if (typeof error === "object" && error !== null && "code" in error && typeof error.code === "string") {
    return error.code
  }
  return undefined
}

app.use(
  cors({
    origin: "http://localhost:5173",
  })
);
app.use(express.json({ limit: "10kb" }));

app.get("/", (_req, res) => {
  res.json({
    message: "API Sistem Informasi Manajemen Sekolah aktif!",
  });
});

app.get("/api/health", (_req, res) => {
  res.json({
    status: "OK",
    service: "School Management API",
  });
});

app.post("/api/auth/register", async (req, res) => {
  const { fullName, email, password } = req.body ?? {};

  if (typeof fullName !== "string" || typeof email !== "string" || typeof password !== "string") {
    res.status(400).json({ message: "Nama, email, dan kata sandi wajib diisi." });
    return;
  }

  const normalizedName = fullName.trim();
  const normalizedEmail = email.trim().toLowerCase();
  if (!normalizedName || normalizedName.length > 160) {
    res.status(400).json({ message: "Nama harus diisi dan maksimal 160 karakter." });
    return;
  }
  if (normalizedEmail.length > 254 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(normalizedEmail)) {
    res.status(400).json({ message: "Alamat email tidak valid." });
    return;
  }
  if (password.length < 8 || password.length > 128) {
    res.status(400).json({ message: "Kata sandi harus terdiri dari 8 sampai 128 karakter." });
    return;
  }
  if (!database) {
    res.status(503).json({ message: "Database belum dikonfigurasi. Atur DB_HOST, DB_USER, dan DB_NAME di backend/.env." });
    return;
  }

  let connection: PoolConnection | undefined;
  try {
    const passwordHash = await hashPassword(password);
    connection = await database.getConnection();
    await connection.beginTransaction();

    const [roles] = await connection.execute<RowDataPacket[]>(
      "SELECT id FROM roles WHERE role_code = ? LIMIT 1",
      ["guardian"],
    );
    if (roles.length === 0) {
      await connection.rollback();
      res.status(503).json({ message: "Role wali siswa belum tersedia. Jalankan pembaruan skema database terlebih dahulu." });
      return;
    }

    const [userResult] = await connection.execute<ResultSetHeader>(
      "INSERT INTO users (full_name, email, password_hash) VALUES (?, ?, ?)",
      [normalizedName, normalizedEmail, passwordHash],
    );
    await connection.execute(
      "INSERT INTO user_roles (user_id, role_id) VALUES (?, ?)",
      [userResult.insertId, roles[0].id],
    );
    await connection.commit();

    res.status(201).json({
      message: "Akun berhasil didaftarkan. Fitur masuk akan tersedia setelah autentikasi diaktifkan.",
      user: { id: String(userResult.insertId), fullName: normalizedName, email: normalizedEmail, role: "guardian" },
    });
  } catch (error) {
    if (connection) {
      try {
        await connection.rollback();
      } catch (rollbackError) {
        console.error("Gagal membatalkan transaksi pendaftaran akun:", rollbackError);
      }
    }

    if (getErrorCode(error) === "ER_DUP_ENTRY") {
      res.status(409).json({ message: "Alamat email sudah terdaftar." });
      return;
    }

    console.error("Pendaftaran akun gagal:", error);
    res.status(500).json({ message: "Terjadi kesalahan server saat mendaftarkan akun." });
  } finally {
    connection?.release();
  }
});

app.listen(PORT, () => {
  console.log(`Backend berjalan di http://localhost:${PORT}`);
  if (!database) {
    console.warn("Database belum dikonfigurasi; endpoint pendaftaran akun belum dapat digunakan.");
  }
});
