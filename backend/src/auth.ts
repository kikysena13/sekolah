import type { NextFunction, Request, Response } from 'express'
import jwt from 'jsonwebtoken'
import { pool } from './db.js'

export type AuthUser = {
  id: number
  name: string
  email: string
  role: 'admin' | 'teacher' | 'lab_officer'
}

declare global {
  namespace Express {
    interface Request {
      authUser?: AuthUser
    }
  }
}

export function signToken(user: AuthUser) {
  return jwt.sign(user, process.env.JWT_SECRET || 'demo-development-secret', { expiresIn: '8h' })
}

export function requireAuth(allowedRoles?: AuthUser['role'][]) {
  return async (req: Request, res: Response, next: NextFunction) => {
    const header = req.headers.authorization
    if (!header?.startsWith('Bearer ')) {
      res.status(401).json({ message: 'Sesi masuk diperlukan.' })
      return
    }

    try {
      const payload = jwt.verify(header.slice(7), process.env.JWT_SECRET || 'demo-development-secret') as AuthUser
      if (allowedRoles && !allowedRoles.includes(payload.role)) {
        res.status(403).json({ message: 'Akses ditolak untuk peran ini.' })
        return
      }

      const [rows] = await pool.query(
        `SELECT u.id, u.full_name, u.email, r.role_code
         FROM users u
         JOIN user_roles ur ON ur.user_id = u.id
         JOIN roles r ON r.id = ur.role_id
         WHERE u.id = ? AND u.is_active = 1
         LIMIT 1`,
        [payload.id],
      )
      const userRows = rows as Array<{ id: number; full_name: string; email: string; role_code: AuthUser['role'] }>
      if (!userRows[0]) {
        res.status(401).json({ message: 'Akun tidak aktif atau tidak ditemukan.' })
        return
      }
      req.authUser = {
        id: userRows[0].id,
        name: userRows[0].full_name,
        email: userRows[0].email,
        role: userRows[0].role_code,
      }
      next()
    } catch {
      res.status(401).json({ message: 'Sesi tidak valid atau sudah berakhir.' })
    }
  }
}
