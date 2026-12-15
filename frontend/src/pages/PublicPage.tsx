import { ArrowRight, ArrowUpRight, BookOpen, Building2, GraduationCap, Heart, Menu, Monitor, School, Star, X } from 'lucide-react'
import { useState } from 'react'
import { Link } from 'react-router-dom'
import classroomPhoto from '../assets/classroom.jpg'
import gardenPhoto from '../assets/school-garden.jpg'
import readingPhoto from '../assets/reading-together.jpg'
import creativityPhoto from '../assets/student-creativity.jpg'

export function PublicBrand({ light = false }: { light?: boolean }) {
  return (
    <Link className={`brand${light ? ' brand-light' : ''}`} to="/" aria-label="Sekolah Dasar, beranda">
      <span className="brand-mark"><BookOpen size={23} strokeWidth={1.8} /></span>
      <span className="brand-copy"><strong>Sekolah Dasar</strong><span>Belajar dengan hati</span></span>
    </Link>
  )
}

export function PublicPage() {
  const [menuOpen, setMenuOpen] = useState(false)
  return (
    <div className="public-site">
      <div className="announcement"><div className="public-container announcement-inner"><span>Selamat datang di portal informasi sekolah</span><span>Untuk orang tua, calon siswa, dan masyarakat</span></div></div>
      <header className="public-header"><div className="public-container nav-inner">
        <PublicBrand />
        <button className="mobile-menu-toggle" type="button" aria-label={menuOpen ? 'Tutup menu' : 'Buka menu'} aria-expanded={menuOpen} onClick={() => setMenuOpen(!menuOpen)}>{menuOpen ? <X size={21} /> : <Menu size={21} />}</button>
        <nav className={`public-nav${menuOpen ? ' public-nav-open' : ''}`} aria-label="Navigasi utama">
          <a className="nav-active" href="#beranda" onClick={() => setMenuOpen(false)}>Beranda</a><a href="#profil" onClick={() => setMenuOpen(false)}>Profil sekolah</a><a href="#program" onClick={() => setMenuOpen(false)}>Program</a><a href="#fasilitas" onClick={() => setMenuOpen(false)}>Fasilitas</a><a href="#berita" onClick={() => setMenuOpen(false)}>Berita</a>
        </nav>
        <Link className="button button-primary nav-cta" to="/login">Masuk <ArrowUpRight size={16} /></Link>
      </div></header>
      <main>
        <section className="home-hero" id="beranda"><div className="public-container hero-grid">
          <div className="hero-copy"><span className="eyebrow-pill">BELAJAR · BERTUMBUH · BERPRESTASI</span><h1>Langkah kecil hari ini,<br />masa depan gemilang.</h1><p>Kenali lingkungan belajar yang hangat, program yang inspiratif, dan ruang bagi setiap anak untuk menemukan potensinya.</p><div className="hero-actions"><a className="button button-primary" href="#profil">Kenali sekolah kami <ArrowRight size={16} /></a><a className="button button-secondary" href="#program">Lihat program</a></div><span className="hero-note">Informasi sekolah, terbuka untuk semua.</span></div>
          <div className="hero-visual"><img src={classroomPhoto} alt="Guru dan siswa belajar bersama di dalam kelas" /><div className="hero-caption"><span className="caption-icon"><BookOpen size={22} /></span><span><strong>Tempat rasa ingin tahu tumbuh.</strong><small>Bersama belajar, bersama menjadi lebih baik.</small></span></div></div>
        </div></section>
        <section className="quick-links public-container" aria-label="Informasi sekolah">
          {[['Profil sekolah', 'Visi, misi, dan cerita kami', <BookOpen size={22} />], ['Program belajar', 'Pengalaman belajar bermakna', <GraduationCap size={22} />], ['Fasilitas', 'Jelajahi lingkungan sekolah', <Building2 size={21} />], ['Pendaftaran', 'Panduan untuk calon siswa', <Monitor size={21} />]].map(([title, detail, icon]) => <a className="quick-link" href="#profil" key={String(title)}><span className="quick-icon">{icon}</span><span><strong>{String(title)}</strong><small>{String(detail)}</small></span><ArrowUpRight className="quick-arrow" size={17} /></a>)}
        </section>
        <section className="about-section public-container" id="profil"><div className="about-copy"><span className="section-kicker">TENTANG SEKOLAH</span><h2>Ruang aman untuk belajar.<br />Ruang luas untuk bertumbuh.</h2><p>Pendidikan dasar bukan hanya tentang pelajaran. Kami merancang pengalaman yang menumbuhkan rasa ingin tahu, kemandirian, dan kepedulian.</p></div><div className="environment-card" id="fasilitas"><h3>Lingkungan yang mendukung</h3><div className="environment-item"><Monitor size={21} /><span><strong>Ruang kelas</strong><small>Nyaman untuk belajar dan berkolaborasi.</small></span></div><div className="environment-item"><BookOpen size={21} /><span><strong>Perpustakaan</strong><small>Menjelajah dunia lewat cerita dan bacaan.</small></span></div><div className="environment-item"><School size={21} /><span><strong>Area bermain</strong><small>Aktif bergerak dan bereksplorasi.</small></span></div></div></section>
        <section className="program-section" id="program"><div className="public-container"><div className="section-heading"><div><h2>Setiap anak punya cara untuk bersinar.</h2><p>Pengalaman belajar yang seimbang, di dalam dan di luar kelas.</p></div></div><div className="program-grid">{[['Literasi & numerasi', 'Membangun fondasi membaca, menulis, dan berpikir logis.', <BookOpen size={21} />], ['Karakter & kebiasaan baik', 'Belajar mandiri, saling menghargai, dan peduli lingkungan.', <Heart size={21} />], ['Minat & kreativitas', 'Ruang untuk mencoba seni, olahraga, dan eksplorasi.', <Star size={21} />]].map(([title, detail, icon]) => <article className="program-card" key={String(title)}><span className="program-icon icon-blue">{icon}</span><div><h3>{String(title)}</h3><p>{String(detail)}</p></div></article>)}</div></div></section>
        <section className="news-section public-container" id="berita"><div className="section-heading"><div><h2>Cerita dari sekolah</h2><p>Intip keseruan belajar dan kebersamaan di lingkungan sekolah.</p></div></div><div className="news-grid">{[[readingPhoto, 'LITERASI', 'Menumbuhkan cinta membaca lewat cerita bersama'], [gardenPhoto, 'LINGKUNGAN', 'Belajar peduli bumi dari kebun kecil sekolah'], [creativityPhoto, 'KREATIVITAS', 'Warna, imajinasi, dan karya dari tangan kecil']].map(([image, category, title]) => <article className="news-card" key={String(title)}><img src={String(image)} alt={String(title)} /><div><span className="news-category">{String(category)}</span><h3>{String(title)}</h3></div></article>)}</div></section>
      </main>
      <footer className="public-footer"><div className="public-container footer-main"><div className="footer-brand"><PublicBrand /><p>Belajar dengan hati, bertumbuh bersama.</p></div><div className="footer-column"><strong>Informasi</strong><a href="#profil">Profil sekolah</a><a href="#program">Program belajar</a><Link to="/login">Masuk untuk staf</Link></div></div><div className="public-container footer-bottom"><span>© 2026 Sekolah Dasar.</span><span>Portal informasi sekolah</span></div></footer>
    </div>
  )
}
