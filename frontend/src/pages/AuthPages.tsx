import { useState, type FormEvent, type ReactNode } from 'react'
import { ArrowRight, BookOpen } from 'lucide-react'
import { Link, useNavigate } from 'react-router-dom'
import { PublicBrand } from './PublicPage'

function AuthLayout({ children, page }: { children: ReactNode; page: 'login' | 'forgot' }) {
  return <main className="auth-page"><section className={`auth-form-panel auth-form-${page}`}><div className="auth-mobile-brand"><PublicBrand /></div><div className="auth-form-content">{children}</div></section><aside className="auth-illustration"><div className="auth-art-copy"><span>SISTEM INFORMASI SEKOLAH</span><p>Belajar hari ini.<br />Bertumbuh setiap hari.</p></div><div className="school-emblem" aria-hidden="true"><div className="emblem-ring ring-outer"><div className="emblem-ring ring-middle"><div className="emblem-ring ring-inner"><div className="emblem-door"><span /></div></div></div></div></div><div className="auth-art-footer"><h2>Ruang untuk tumbuh.</h2><p>Belajar bersama, melangkah lebih jauh.</p></div></aside></main>
}

export function LoginPage() {
  const [visible, setVisible] = useState(false)
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [message, setMessage] = useState('')
  const [loading, setLoading] = useState(false)
  const navigate = useNavigate()

  async function submit(event: FormEvent) {
    event.preventDefault()
    setLoading(true)
    setMessage('')
    try {
      const response = await fetch('http://127.0.0.1:3000/api/auth/login', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ email, password }) })
      const data = await response.json() as { token?: string; user?: { role: 'admin' | 'teacher' | 'lab_officer' }; message?: string }
      if (!response.ok || !data.token || !data.user) { setMessage(data.message || 'Masuk gagal.'); return }
      localStorage.setItem('school-auth', JSON.stringify({ token: data.token, user: data.user }))
      navigate({ admin: '/admin/dashboard', teacher: '/teacher/dashboard', lab_officer: '/laboratory/dashboard' }[data.user.role])
    } catch {
      setMessage('Backend tidak dapat dijangkau.')
    } finally {
      setLoading(false)
    }
  }

  return <AuthLayout page="login"><div className="auth-heading"><h1>Selamat datang kembali.</h1><p>Masuk untuk melanjutkan ke sistem informasi sekolah.</p></div><form className="auth-form" onSubmit={submit}>
    <label htmlFor="login-email">Alamat email</label><input id="login-email" type="email" value={email} onChange={(event) => setEmail(event.target.value)} required autoComplete="username" />
    <label htmlFor="login-password">Kata sandi</label><div className="password-field"><input id="login-password" type={visible ? 'text' : 'password'} value={password} onChange={(event) => setPassword(event.target.value)} required autoComplete="current-password" /><button type="button" className="password-toggle" onClick={() => setVisible(!visible)} aria-label="Tampilkan kata sandi"><BookOpen size={16} /></button></div>
    <div className="auth-options"><label className="remember-option"><input type="checkbox" />Ingat saya</label><Link to="/forgot-password">Lupa kata sandi?</Link></div>
    <button className="button button-primary auth-submit" type="submit" disabled={loading}>{loading ? 'Memproses...' : 'Masuk'}</button>{message && <p className="auth-message" role="status">{message}</p>}
  </form><div className="demo-accounts"><strong>Akun demo</strong>{[['Administrator','admin@sekolah.test'],['Guru','guru@sekolah.test'],['Petugas Laboratorium','lab@sekolah.test']].map(([label, demoEmail]) => <button type="button" key={demoEmail} onClick={() => { setEmail(demoEmail); setPassword('demo123') }}><span>{label}</span><small>{demoEmail} · demo123</small></button>)}</div></AuthLayout>
}

export function ForgotPasswordPage() {
  const [message, setMessage] = useState('')
  function submit(event: FormEvent) { event.preventDefault(); setMessage('Tautan pemulihan telah dicatat untuk akun contoh.') }
  return <AuthLayout page="forgot"><div className="auth-heading"><span className="section-kicker">PEMULIHAN AKUN</span><h1>Lupa kata sandi?</h1><p>Masukkan alamat email akun Anda untuk memulai pemulihan kata sandi.</p></div><form className="auth-form forgot-form" onSubmit={submit}><label htmlFor="recovery-email">Alamat email</label><input id="recovery-email" type="email" required /><button className="button button-primary auth-submit" type="submit">Kirim tautan pemulihan</button>{message && <p className="auth-message">{message}</p>}</form><Link className="back-to-login" to="/login"><ArrowRight size={15} className="back-arrow" />Kembali ke halaman masuk</Link></AuthLayout>
}
