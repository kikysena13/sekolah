import type { ReactNode } from 'react'
import { Navigate } from 'react-router-dom'

type Role = 'admin' | 'teacher' | 'lab_officer'

export function RoleGuard({ role, children }: { role: Role; children: ReactNode }) {
  const raw = localStorage.getItem('school-auth')
  if (!raw) return <Navigate to="/login" replace />

  let sessionRole: Role | undefined
  try {
    const session = JSON.parse(raw) as { user?: { role?: Role } }
    sessionRole = session.user?.role
  } catch {
    return <Navigate to="/login" replace />
  }

  if (sessionRole !== role) return <Navigate to="/403" replace />
  return <>{children}</>
}
