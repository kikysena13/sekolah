import bcrypt from 'bcryptjs'
import mysql from 'mysql2/promise'
import fs from 'node:fs/promises'
import path from 'node:path'

async function main() {
  const host = process.env.DB_HOST || 'localhost'
  const port = Number(process.env.DB_PORT || 3306)
  const user = process.env.DB_USER || 'root'
  const password = process.env.DB_PASSWORD || ''

  const bootstrap = await mysql.createConnection({ host, port, user, password, multipleStatements: true })
  const schemaPath = path.resolve(process.cwd(), '../database.sql')
  const schema = await fs.readFile(schemaPath, 'utf8')
  await bootstrap.query(schema)
  await bootstrap.end()

  const db = await mysql.createConnection({
    host,
    port,
    user,
    password,
    database: process.env.DB_NAME || 'db_sekolah_sd1natar',
  })

  const demos = [
    ['Admin Sekolah', 'admin@sekolah.test', 'demo123', 'admin'],
    ['Ratna Wulandari', 'guru@sekolah.test', 'demo123', 'teacher'],
    ['Petugas Laboratorium', 'lab@sekolah.test', 'demo123', 'lab_officer'],
  ] as const

  for (const [name, email, demoPassword, roleCode] of demos) {
    const hash = await bcrypt.hash(demoPassword, 10)
    await db.execute(
      'INSERT INTO users (full_name, email, password_hash, is_active) VALUES (?, ?, ?, 1) ON DUPLICATE KEY UPDATE full_name = VALUES(full_name), password_hash = VALUES(password_hash), is_active = 1',
      [name, email, hash],
    )
    await db.execute(
      `INSERT IGNORE INTO user_roles (user_id, role_id)
       SELECT u.id, r.id FROM users u JOIN roles r ON r.role_code = ?
       WHERE u.email = ?`,
      [roleCode, email],
    )
  }

  await db.execute(
    `INSERT IGNORE INTO teachers (user_id, employee_number)
     SELECT u.id, 'G-2026001' FROM users u WHERE u.email = 'guru@sekolah.test'`,
  )
  await db.execute(
    `INSERT IGNORE INTO academic_years (year_name, start_date, end_date, is_active)
     VALUES ('2026/2027', '2026-07-13', '2027-06-12', 1)`,
  )
  await db.execute("UPDATE academic_years SET is_active = 0 WHERE year_name <> '2026/2027'", [])
  await db.execute("UPDATE academic_years SET is_active = 1 WHERE year_name = '2026/2027'", [])

  const [yearRows] = await db.execute(
    "SELECT id FROM academic_years WHERE year_name = '2026/2027' LIMIT 1",
  )
  const [gradeRows] = await db.execute(
    "SELECT id FROM grade_levels WHERE grade_number = 4 LIMIT 1",
  )
  const [teacherRows] = await db.execute(
    `SELECT t.id FROM teachers t JOIN users u ON u.id = t.user_id
     WHERE u.email = 'guru@sekolah.test' LIMIT 1`,
  )
  const yearId = (yearRows as Array<{ id: number }>)[0]?.id
  const gradeId = (gradeRows as Array<{ id: number }>)[0]?.id
  const teacherId = (teacherRows as Array<{ id: number }>)[0]?.id

  if (yearId && gradeId) {
    await db.execute(
      `INSERT IGNORE INTO class_groups (academic_year_id, grade_level_id, section_code, homeroom_teacher_id)
       VALUES (?, ?, 'A', ?)`,
      [yearId, gradeId, teacherId || null],
    )
    const [classRows] = await db.execute(
      "SELECT id FROM class_groups WHERE academic_year_id = ? AND grade_level_id = ? AND section_code = 'A' LIMIT 1",
      [yearId, gradeId],
    )
    const classId = (classRows as Array<{ id: number }>)[0]?.id
    if (classId) {
      const names = [
        'Alya Putri', 'Bima Pratama', 'Citra Maharani', 'Dafa Saputra',
        'Eka Wulandari', 'Fajar Nugraha', 'Gita Ayu', 'Hadi Santoso',
        'Indah Permata', 'Joko Susilo', 'Kirana Sari', 'Lukman Hakim',
        'Maya Lestari', 'Naufal Rizki', 'Olivia Putri', 'Putra Wijaya',
        'Qori Amalia', 'Raka Pratama', 'Salsa Maharani', 'Tegar Hidayat',
        'Umi Kalsum', 'Vina Oktavia', 'Wahyu Saputra', 'Xena Laras',
        'Yoga Permana', 'Zahra Aulia', 'Arga Firmansyah', 'Bella Cahya',
        'Candra Wijaya', 'Dina Safitri',
      ]
      for (let index = 0; index < names.length; index += 1) {
        const number = `S-2026${String(index + 1).padStart(3, '0')}`
        const studentName = names[index] ?? ''
        await db.execute(
          `INSERT IGNORE INTO students (student_number, full_name, gender, status_id)
           SELECT ?, ?, ?, id FROM student_statuses WHERE status_code = 'active'`,
          [number, studentName, index % 2 === 0 ? 'P' : 'L'],
        )
        await db.execute(
          `INSERT IGNORE INTO student_enrollments (student_id, class_group_id, status_id, enrolled_on)
           SELECT s.id, ?, es.id, '2026-07-13'
           FROM students s
           JOIN enrollment_statuses es ON es.status_code = 'enrolled'
           WHERE s.student_number = ?`,
          [classId, number],
        )
      }
    }
  }

  await db.end()
  console.log('Database schema and demo accounts are ready.')
}

main().catch((error) => {
  console.error(error)
  process.exit(1)
})
