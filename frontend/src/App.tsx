import { BrowserRouter, Route, Routes, useLocation } from 'react-router-dom'
import { RoleGuard } from './components/RoleGuard'
import { ForgotPasswordPage, LoginPage } from './pages/AuthPages'
import { AdminDashboard, AdminModulePage, AttendancePage, LaboratoryDashboard, SharedPage, TeacherDashboard, type ModuleConfig } from './pages/InternalPages'
import { PublicPage } from './pages/PublicPage'
import './App.css'

const adminModules: Record<string, ModuleConfig> = {
  students: { title:'Data Siswa', description:'Kelola identitas, status, dan data akademik siswa.', searchPlaceholder:'Cari nama atau NIS siswa...', columns:['NIS','Nama siswa','Jenis kelamin','Kelas','Status'], primaryAction:'Tambah siswa', rows:[['S-2026001','Alya Putri','Perempuan','IV A','Aktif'],['S-2026002','Bima Pratama','Laki-laki','IV A','Aktif'],['S-2026003','Citra Maharani','Perempuan','IV B','Aktif'],['S-2026004','Dafa Saputra','Laki-laki','V A','Aktif']] },
  teachers: { title:'Data Guru', description:'Kelola profil, pengajaran, dan akun guru.', searchPlaceholder:'Cari nama atau NIP guru...', columns:['NIP','Nama guru','Mata pelajaran','Kelas','Status'], primaryAction:'Tambah guru', rows:[['G-2026001','Ratna Wulandari, S.Pd.','Guru Kelas','IV A','Aktif']] },
  classes: { title:'Manajemen Kelas', description:'Kelola kelas, wali kelas, ruang, dan kapasitas.', searchPlaceholder:'Cari nama kelas...', columns:['Kode','Nama kelas','Wali kelas','Jumlah siswa','Status'], primaryAction:'Tambah kelas', rows:[['K-IVA','IV A','Ratna Wulandari','30','Aktif'],['K-IVB','IV B','Guru contoh','28','Aktif']] },
  'academic-years': { title:'Tahun Ajaran', description:'Kelola periode akademik dan tahun ajaran aktif.', searchPlaceholder:'Cari tahun ajaran...', columns:['Periode','Mulai','Selesai','Semester','Status'], primaryAction:'Tambah tahun ajaran', rows:[['2026/2027','13 Juli 2026','12 Juni 2027','Ganjil','Aktif']] },
  placements: { title:'Penempatan Siswa', description:'Kelola penempatan siswa pada kelas aktif.', searchPlaceholder:'Cari siswa atau kelas...', columns:['NIS','Nama siswa','Kelas asal','Kelas tujuan','Status'], primaryAction:'Tambah penempatan', rows:[['S-2026001','Alya Putri','III B','IV A','Terlaksana']] },
  monitoring: { title:'Monitoring Absensi', description:'Pantau rekap kehadiran siswa.', searchPlaceholder:'Cari kelas atau wali kelas...', columns:['Kelas','Wali kelas','Hadir','Izin','Sakit','Alpa'], primaryAction:'Ekspor data', rows:[['IV A','Ratna Wulandari','28','1','1','0']] },
  reports: { title:'Laporan Absensi', description:'Lihat dan unduh laporan berdasarkan periode.', searchPlaceholder:'Cari periode laporan...', columns:['Periode','Jenis','Ruang lingkup','Tanggal','Status'], primaryAction:'Buat laporan', rows:[['November 2026','Bulanan','Seluruh kelas','9 Nov 2026','Siap']] },
  users: { title:'Manajemen Pengguna', description:'Kelola akun, role akses, dan status pengguna.', searchPlaceholder:'Cari nama atau email...', columns:['Nama','Email','Role','Terakhir masuk','Status'], primaryAction:'Tambah pengguna', rows:[['Admin Sekolah','admin@sekolah.test','Administrator','9 Nov 2026','Aktif'],['Ratna Wulandari','guru@sekolah.test','Guru','9 Nov 2026','Aktif'],['Petugas Laboratorium','lab@sekolah.test','Lab Officer','9 Nov 2026','Aktif']] },
}

function AppRoutes() {
  const location = useLocation()
  const isAuth = location.pathname === '/login' || location.pathname === '/forgot-password'
  return <div className={isAuth ? 'app-shell auth-shell' : 'app-shell'}><Routes>
    <Route path="/" element={<PublicPage />} />
    <Route path="/login" element={<LoginPage />} />
    <Route path="/forgot-password" element={<ForgotPasswordPage />} />
    <Route path="/admin/dashboard" element={<RoleGuard role="admin"><AdminDashboard /></RoleGuard>} />
    {Object.entries(adminModules).map(([key,config]) => <Route key={key} path={`/admin/${key}`} element={<RoleGuard role="admin"><AdminModulePage config={config} /></RoleGuard>} />)}
    <Route path="/teacher/dashboard" element={<RoleGuard role="teacher"><TeacherDashboard /></RoleGuard>} />
    <Route path="/teacher/attendance" element={<RoleGuard role="teacher"><AttendancePage /></RoleGuard>} />
    {['classes','students','history','reports'].map(path => <Route key={path} path={`/teacher/${path}`} element={<RoleGuard role="teacher"><TeacherDashboard /></RoleGuard>} />)}
    <Route path="/laboratory/dashboard" element={<RoleGuard role="lab_officer"><LaboratoryDashboard /></RoleGuard>} />
    <Route path="/shared/notifications" element={<SharedPage kind="notifications" />} />
    <Route path="/shared/profile" element={<SharedPage kind="profile" />} />
    <Route path="/shared/settings" element={<SharedPage kind="settings" />} />
    <Route path="/403" element={<SharedPage kind="403" />} />
    <Route path="/404" element={<SharedPage kind="404" />} />
    <Route path="*" element={<SharedPage kind="404" />} />
  </Routes></div>
}

export default function App() {
  return <BrowserRouter><AppRoutes /></BrowserRouter>
}
