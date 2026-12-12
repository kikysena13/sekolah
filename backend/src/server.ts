
import express from "express";
import cors from "cors";
import dotenv from "dotenv";
import bcrypt from "bcryptjs";
import { pool } from "./db.js";
import { requireAuth, signToken, type AuthUser } from "./auth.js";

dotenv.config();

const app = express();
const PORT = Number(process.env.PORT) || 3000;

app.use(
  cors({
    origin: "http://localhost:5173",
  })
);
app.use(express.json());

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

  app.post("/api/auth/login", async (req, res) => {
    const email = String(req.body.email || "").trim().toLowerCase();
    const password = String(req.body.password || "");
    if (!email || !password) {
      res.status(400).json({ message: "Email dan kata sandi wajib diisi." });
      return;
    }

    try {
      const [rows] = await pool.query(
        `SELECT u.id, u.full_name, u.email, u.password_hash, r.role_code
         FROM users u
         JOIN user_roles ur ON ur.user_id = u.id
         JOIN roles r ON r.id = ur.role_id
         WHERE u.email = ? AND u.is_active = 1
         LIMIT 1`,
        [email],
      );
      const users = rows as Array<{ id: number; full_name: string; email: string; password_hash: string; role_code: AuthUser["role"] }>;
      const user = users[0];
      if (!user || !(await bcrypt.compare(password, user.password_hash))) {
        res.status(401).json({ message: "Email atau kata sandi tidak sesuai." });
        return;
      }

      await pool.execute("UPDATE users SET last_login_at = NOW() WHERE id = ?", [user.id]);
      const authUser: AuthUser = { id: user.id, name: user.full_name, email: user.email, role: user.role_code };
      res.json({ token: signToken(authUser), user: authUser });
    } catch (error) {
      console.error("Login error:", error);
      res.status(503).json({ message: "Database belum siap. Jalankan npm run db:seed." });
    }
  });

  app.get("/api/auth/me", requireAuth(), (req, res) => {
    res.json({ user: req.authUser });
  });

  app.post("/api/auth/logout", requireAuth(), (_req, res) => {
    res.json({ message: "Berhasil keluar." });
  });

  app.get("/api/dashboard", requireAuth(["admin"]), async (_req, res) => {
    try {
      const [studentRows] = await pool.query("SELECT COUNT(*) AS count FROM students");
      const [teacherRows] = await pool.query("SELECT COUNT(*) AS count FROM teachers");
      const [classRows] = await pool.query("SELECT COUNT(*) AS count FROM class_groups");
      const studentCount = (studentRows as Array<{ count: number }>)[0];
      const teacherCount = (teacherRows as Array<{ count: number }>)[0];
      const classCount = (classRows as Array<{ count: number }>)[0];
      res.json({
        students: (studentCount as { count: number }).count,
        teachers: (teacherCount as { count: number }).count,
        classes: (classCount as { count: number }).count,
        attendance: { present: 342, permission: 6, sick: 4, absent: 8 },
      });
    } catch (error) {
      console.error("Dashboard error:", error);
      res.status(503).json({ message: "Data dashboard belum tersedia." });
    }
  });

  app.get("/api/students", requireAuth(["admin", "teacher"]), async (req, res) => {
    try {
      const search = String(req.query.search || "").trim();
      const [rows] = await pool.query(
        `SELECT s.id, s.student_number, s.full_name, s.gender,
                COALESCE(st.status_name, 'Aktif') AS status_name
         FROM students s
         JOIN student_statuses st ON st.id = s.status_id
         WHERE (? = '' OR s.full_name LIKE ? OR s.student_number LIKE ?)
         ORDER BY s.full_name
         LIMIT 100`,
        [search, `%${search}%`, `%${search}%`],
      );
      res.json({ students: rows });
    } catch (error) {
      console.error("Students error:", error);
      res.status(503).json({ message: "Data siswa belum tersedia." });
    }
  });

  app.get("/api/teachers", requireAuth(["admin"]), async (_req, res) => {
    try {
      const [rows] = await pool.query(
        `SELECT t.id, t.employee_number, u.full_name, u.email, u.is_active
         FROM teachers t JOIN users u ON u.id = t.user_id
         ORDER BY u.full_name`,
      );
      res.json({ teachers: rows });
    } catch (error) {
      console.error("Teachers error:", error);
      res.status(503).json({ message: "Data guru belum tersedia." });
    }
  });

  app.get("/api/classes", requireAuth(["admin", "teacher"]), async (_req, res) => {
    try {
      const [rows] = await pool.query(
        `SELECT cg.id, ay.year_name, gl.grade_name, cg.section_code,
                u.full_name AS homeroom_teacher
         FROM class_groups cg
         JOIN academic_years ay ON ay.id = cg.academic_year_id
         JOIN grade_levels gl ON gl.id = cg.grade_level_id
         LEFT JOIN teachers t ON t.id = cg.homeroom_teacher_id
         LEFT JOIN users u ON u.id = t.user_id
         ORDER BY ay.start_date DESC, gl.grade_number, cg.section_code`,
      );
      res.json({ classes: rows });
    } catch (error) {
      console.error("Classes error:", error);
      res.status(503).json({ message: "Data kelas belum tersedia." });
    }
  });

app.listen(PORT, () => {
  console.log(`Backend berjalan di http://localhost:${PORT}`);
});
