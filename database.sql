-- Skema MySQL 8.0.16+ untuk Sistem Informasi Manajemen SD Negeri 1 Natar.
-- Tabel transaksi dipisah menjadi header/detail; data stok dan laporan dihitung
-- dari tabel sumber agar tidak menyimpan nilai turunan yang mudah tidak sinkron.

CREATE DATABASE IF NOT EXISTS db_sekolah_sd1natar
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE db_sekolah_sd1natar;

-- Identitas, akses, dan akun
CREATE TABLE IF NOT EXISTS roles (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  role_code VARCHAR(40) NOT NULL,
  role_name VARCHAR(80) NOT NULL,
  description VARCHAR(255) NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_roles_code (role_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS permissions (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  permission_code VARCHAR(80) NOT NULL,
  permission_name VARCHAR(120) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_permissions_code (permission_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS role_permissions (
  role_id SMALLINT UNSIGNED NOT NULL,
  permission_id SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (role_id, permission_id),
  CONSTRAINT fk_role_permissions_role FOREIGN KEY (role_id)
    REFERENCES roles (id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_role_permissions_permission FOREIGN KEY (permission_id)
    REFERENCES permissions (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS users (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  full_name VARCHAR(160) NOT NULL,
  email VARCHAR(254) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  phone_number VARCHAR(30) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  email_verified_at DATETIME NULL,
  last_login_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_email (email),
  KEY ix_users_active_name (is_active, full_name),
  CONSTRAINT chk_users_is_active CHECK (is_active IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS user_roles (
  user_id BIGINT UNSIGNED NOT NULL,
  role_id SMALLINT UNSIGNED NOT NULL,
  assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, role_id),
  CONSTRAINT fk_user_roles_user FOREIGN KEY (user_id)
    REFERENCES users (id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_user_roles_role FOREIGN KEY (role_id)
    REFERENCES roles (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS auth_sessions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  token_hash CHAR(64) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expires_at DATETIME NOT NULL,
  revoked_at DATETIME NULL,
  ip_address VARCHAR(45) NULL,
  user_agent VARCHAR(500) NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_auth_sessions_token_hash (token_hash),
  KEY ix_auth_sessions_user_expiry (user_id, expires_at),
  CONSTRAINT fk_auth_sessions_user FOREIGN KEY (user_id)
    REFERENCES users (id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_auth_sessions_expiry CHECK (expires_at > created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS password_reset_tokens (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  token_hash CHAR(64) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expires_at DATETIME NOT NULL,
  used_at DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_password_reset_token_hash (token_hash),
  KEY ix_password_reset_user_expiry (user_id, expires_at),
  CONSTRAINT fk_password_reset_user FOREIGN KEY (user_id)
    REFERENCES users (id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_password_reset_expiry CHECK (expires_at > created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS user_preferences (
  user_id BIGINT UNSIGNED NOT NULL,
  language_code VARCHAR(10) NOT NULL DEFAULT 'id',
  time_zone VARCHAR(64) NOT NULL DEFAULT 'Asia/Jakarta',
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id),
  CONSTRAINT fk_user_preferences_user FOREIGN KEY (user_id)
    REFERENCES users (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Data referensi sekolah dan akademik
CREATE TABLE IF NOT EXISTS teachers (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  employee_number VARCHAR(40) NOT NULL,
  hire_date DATE NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_teachers_user (user_id),
  UNIQUE KEY uq_teachers_employee_number (employee_number),
  CONSTRAINT fk_teachers_user FOREIGN KEY (user_id)
    REFERENCES users (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS student_statuses (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  status_code VARCHAR(30) NOT NULL,
  status_name VARCHAR(80) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_student_statuses_code (status_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS students (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  student_number VARCHAR(40) NOT NULL,
  national_student_number VARCHAR(20) NULL,
  full_name VARCHAR(160) NOT NULL,
  gender CHAR(1) NOT NULL,
  birth_date DATE NULL,
  address VARCHAR(500) NULL,
  status_id SMALLINT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_students_number (student_number),
  UNIQUE KEY uq_students_national_number (national_student_number),
  KEY ix_students_status_name (status_id, full_name),
  CONSTRAINT fk_students_status FOREIGN KEY (status_id)
    REFERENCES student_statuses (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_students_gender CHECK (gender IN ('L', 'P'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS guardians (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  full_name VARCHAR(160) NOT NULL,
  phone_number VARCHAR(30) NULL,
  email VARCHAR(254) NULL,
  address VARCHAR(500) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY ix_guardians_name (full_name),
  KEY ix_guardians_phone (phone_number)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS student_guardians (
  student_id BIGINT UNSIGNED NOT NULL,
  guardian_id BIGINT UNSIGNED NOT NULL,
  relationship_name VARCHAR(40) NOT NULL,
  is_primary TINYINT(1) NOT NULL DEFAULT 0,
  primary_student_id BIGINT UNSIGNED
    GENERATED ALWAYS AS (CASE WHEN is_primary = 1 THEN student_id ELSE NULL END) STORED,
  PRIMARY KEY (student_id, guardian_id),
  UNIQUE KEY uq_student_guardians_one_primary (primary_student_id),
  KEY ix_student_guardians_guardian (guardian_id),
  CONSTRAINT fk_student_guardians_student FOREIGN KEY (student_id)
    REFERENCES students (id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_student_guardians_guardian FOREIGN KEY (guardian_id)
    REFERENCES guardians (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_student_guardians_primary CHECK (is_primary IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS academic_years (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  year_name VARCHAR(20) NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 0,
  active_slot TINYINT
    GENERATED ALWAYS AS (CASE WHEN is_active = 1 THEN 1 ELSE NULL END) STORED,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_academic_years_name (year_name),
  UNIQUE KEY uq_academic_years_one_active (active_slot),
  CONSTRAINT chk_academic_years_dates CHECK (end_date > start_date),
  CONSTRAINT chk_academic_years_active CHECK (is_active IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS grade_levels (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  grade_number TINYINT UNSIGNED NOT NULL,
  grade_name VARCHAR(40) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_grade_levels_number (grade_number)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS room_types (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  type_code VARCHAR(30) NOT NULL,
  type_name VARCHAR(80) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_room_types_code (type_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS school_rooms (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  room_type_id SMALLINT UNSIGNED NOT NULL,
  room_code VARCHAR(30) NOT NULL,
  room_name VARCHAR(100) NOT NULL,
  building_name VARCHAR(100) NULL,
  capacity SMALLINT UNSIGNED NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (id),
  UNIQUE KEY uq_school_rooms_code (room_code),
  KEY ix_school_rooms_type (room_type_id),
  CONSTRAINT fk_school_rooms_type FOREIGN KEY (room_type_id)
    REFERENCES room_types (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_school_rooms_active CHECK (is_active IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS class_groups (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  academic_year_id BIGINT UNSIGNED NOT NULL,
  grade_level_id SMALLINT UNSIGNED NOT NULL,
  section_code VARCHAR(20) NOT NULL,
  homeroom_teacher_id BIGINT UNSIGNED NULL,
  room_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_class_groups_year_grade_section (academic_year_id, grade_level_id, section_code),
  KEY ix_class_groups_teacher (homeroom_teacher_id),
  KEY ix_class_groups_room (room_id),
  CONSTRAINT fk_class_groups_year FOREIGN KEY (academic_year_id)
    REFERENCES academic_years (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_class_groups_grade FOREIGN KEY (grade_level_id)
    REFERENCES grade_levels (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_class_groups_teacher FOREIGN KEY (homeroom_teacher_id)
    REFERENCES teachers (id) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_class_groups_room FOREIGN KEY (room_id)
    REFERENCES school_rooms (id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS enrollment_statuses (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  status_code VARCHAR(30) NOT NULL,
  status_name VARCHAR(80) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_enrollment_statuses_code (status_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS student_enrollments (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  student_id BIGINT UNSIGNED NOT NULL,
  class_group_id BIGINT UNSIGNED NOT NULL,
  status_id SMALLINT UNSIGNED NOT NULL,
  enrolled_on DATE NOT NULL,
  ended_on DATE NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_student_enrollments_class (student_id, class_group_id),
  UNIQUE KEY uq_student_enrollments_id_class (id, class_group_id),
  KEY ix_student_enrollments_class_status (class_group_id, status_id),
  KEY ix_student_enrollments_student (student_id, enrolled_on),
  CONSTRAINT fk_student_enrollments_student FOREIGN KEY (student_id)
    REFERENCES students (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_student_enrollments_class FOREIGN KEY (class_group_id)
    REFERENCES class_groups (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_student_enrollments_status FOREIGN KEY (status_id)
    REFERENCES enrollment_statuses (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_student_enrollments_dates CHECK (ended_on IS NULL OR ended_on >= enrolled_on)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS subjects (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  subject_code VARCHAR(30) NOT NULL,
  subject_name VARCHAR(120) NOT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (id),
  UNIQUE KEY uq_subjects_code (subject_code),
  CONSTRAINT chk_subjects_active CHECK (is_active IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS teaching_assignments (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  class_group_id BIGINT UNSIGNED NOT NULL,
  subject_id BIGINT UNSIGNED NOT NULL,
  teacher_id BIGINT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_teaching_assignments (class_group_id, subject_id, teacher_id),
  KEY ix_teaching_assignments_teacher (teacher_id, class_group_id),
  CONSTRAINT fk_teaching_assignments_class FOREIGN KEY (class_group_id)
    REFERENCES class_groups (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_teaching_assignments_subject FOREIGN KEY (subject_id)
    REFERENCES subjects (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_teaching_assignments_teacher FOREIGN KEY (teacher_id)
    REFERENCES teachers (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS class_timetables (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  teaching_assignment_id BIGINT UNSIGNED NOT NULL,
  room_id BIGINT UNSIGNED NULL,
  weekday TINYINT UNSIGNED NOT NULL,
  starts_at TIME NOT NULL,
  ends_at TIME NOT NULL,
  PRIMARY KEY (id),
  KEY ix_class_timetables_assignment_day (teaching_assignment_id, weekday, starts_at),
  KEY ix_class_timetables_room_day (room_id, weekday, starts_at),
  CONSTRAINT fk_class_timetables_assignment FOREIGN KEY (teaching_assignment_id)
    REFERENCES teaching_assignments (id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_class_timetables_room FOREIGN KEY (room_id)
    REFERENCES school_rooms (id) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT chk_class_timetables_weekday CHECK (weekday BETWEEN 1 AND 7),
  CONSTRAINT chk_class_timetables_time CHECK (ends_at > starts_at)
) ENGINE=InnoDB;

-- Absensi disimpan sebagai sesi (header) dan catatan per siswa (detail).
CREATE TABLE IF NOT EXISTS attendance_session_statuses (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  status_code VARCHAR(30) NOT NULL,
  status_name VARCHAR(80) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_attendance_session_statuses_code (status_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS attendance_statuses (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  status_code VARCHAR(20) NOT NULL,
  status_name VARCHAR(50) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_attendance_statuses_code (status_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS attendance_sessions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  class_group_id BIGINT UNSIGNED NOT NULL,
  attendance_date DATE NOT NULL,
  status_id SMALLINT UNSIGNED NOT NULL,
  created_by BIGINT UNSIGNED NOT NULL,
  submitted_by BIGINT UNSIGNED NULL,
  submitted_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_attendance_sessions_class_date (class_group_id, attendance_date),
  UNIQUE KEY uq_attendance_sessions_id_class (id, class_group_id),
  KEY ix_attendance_sessions_date_status (attendance_date, status_id),
  CONSTRAINT fk_attendance_sessions_class FOREIGN KEY (class_group_id)
    REFERENCES class_groups (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_attendance_sessions_status FOREIGN KEY (status_id)
    REFERENCES attendance_session_statuses (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_attendance_sessions_creator FOREIGN KEY (created_by)
    REFERENCES users (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_attendance_sessions_submitter FOREIGN KEY (submitted_by)
    REFERENCES users (id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS attendance_records (
  attendance_session_id BIGINT UNSIGNED NOT NULL,
  student_enrollment_id BIGINT UNSIGNED NOT NULL,
  attendance_status_id SMALLINT UNSIGNED NOT NULL,
  marked_by BIGINT UNSIGNED NOT NULL,
  marked_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  note VARCHAR(500) NULL,
  PRIMARY KEY (attendance_session_id, student_enrollment_id),
  KEY ix_attendance_records_enrollment (student_enrollment_id),
  KEY ix_attendance_records_status (attendance_status_id),
  CONSTRAINT fk_attendance_records_session FOREIGN KEY (attendance_session_id)
    REFERENCES attendance_sessions (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_attendance_records_enrollment FOREIGN KEY (student_enrollment_id)
    REFERENCES student_enrollments (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_attendance_records_status FOREIGN KEY (attendance_status_id)
    REFERENCES attendance_statuses (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_attendance_records_marker FOREIGN KEY (marked_by)
    REFERENCES users (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Notifikasi dapat ditujukan ke banyak pengguna; status baca disimpan per penerima.
CREATE TABLE IF NOT EXISTS notification_types (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  type_code VARCHAR(40) NOT NULL,
  type_name VARCHAR(80) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_notification_types_code (type_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS notifications (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  notification_type_id SMALLINT UNSIGNED NOT NULL,
  created_by BIGINT UNSIGNED NULL,
  title VARCHAR(180) NOT NULL,
  body TEXT NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY ix_notifications_type_created (notification_type_id, created_at),
  CONSTRAINT fk_notifications_type FOREIGN KEY (notification_type_id)
    REFERENCES notification_types (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_notifications_creator FOREIGN KEY (created_by)
    REFERENCES users (id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS notification_recipients (
  notification_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  delivered_at DATETIME NULL,
  read_at DATETIME NULL,
  PRIMARY KEY (notification_id, user_id),
  KEY ix_notification_recipients_user_read (user_id, read_at),
  CONSTRAINT fk_notification_recipients_notification FOREIGN KEY (notification_id)
    REFERENCES notifications (id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_notification_recipients_user FOREIGN KEY (user_id)
    REFERENCES users (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS notification_preferences (
  user_id BIGINT UNSIGNED NOT NULL,
  notification_type_id SMALLINT UNSIGNED NOT NULL,
  is_enabled TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (user_id, notification_type_id),
  CONSTRAINT fk_notification_preferences_user FOREIGN KEY (user_id)
    REFERENCES users (id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_notification_preferences_type FOREIGN KEY (notification_type_id)
    REFERENCES notification_types (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_notification_preferences_enabled CHECK (is_enabled IN (0, 1))
) ENGINE=InnoDB;

-- Audit log memakai tabel referensi untuk action/entity, bukan kolom JSON campuran.
CREATE TABLE IF NOT EXISTS audit_actions (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  action_code VARCHAR(40) NOT NULL,
  action_name VARCHAR(100) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_audit_actions_code (action_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS audit_entity_types (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  entity_code VARCHAR(60) NOT NULL,
  entity_name VARCHAR(100) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_audit_entity_types_code (entity_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS audit_logs (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NULL,
  action_id SMALLINT UNSIGNED NOT NULL,
  entity_type_id SMALLINT UNSIGNED NOT NULL,
  entity_id BIGINT UNSIGNED NULL,
  description VARCHAR(1000) NULL,
  ip_address VARCHAR(45) NULL,
  user_agent VARCHAR(500) NULL,
  occurred_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY ix_audit_logs_user_time (user_id, occurred_at),
  KEY ix_audit_logs_entity_time (entity_type_id, entity_id, occurred_at),
  KEY ix_audit_logs_action_time (action_id, occurred_at),
  CONSTRAINT fk_audit_logs_user FOREIGN KEY (user_id)
    REFERENCES users (id) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_audit_logs_action FOREIGN KEY (action_id)
    REFERENCES audit_actions (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_audit_logs_entity_type FOREIGN KEY (entity_type_id)
    REFERENCES audit_entity_types (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Laboratorium, katalog inventaris, dan stok berbasis ledger.
CREATE TABLE IF NOT EXISTS laboratories (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  room_id BIGINT UNSIGNED NOT NULL,
  lab_code VARCHAR(30) NOT NULL,
  lab_name VARCHAR(120) NOT NULL,
  manager_teacher_id BIGINT UNSIGNED NULL,
  description VARCHAR(500) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (id),
  UNIQUE KEY uq_laboratories_room (room_id),
  UNIQUE KEY uq_laboratories_code (lab_code),
  CONSTRAINT fk_laboratories_room FOREIGN KEY (room_id)
    REFERENCES school_rooms (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_laboratories_manager FOREIGN KEY (manager_teacher_id)
    REFERENCES teachers (id) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT chk_laboratories_active CHECK (is_active IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS inventory_categories (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  category_code VARCHAR(40) NOT NULL,
  category_name VARCHAR(100) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_inventory_categories_code (category_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS inventory_units (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  unit_code VARCHAR(20) NOT NULL,
  unit_name VARCHAR(60) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_inventory_units_code (unit_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS inventory_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  item_code VARCHAR(40) NOT NULL,
  item_name VARCHAR(160) NOT NULL,
  category_id BIGINT UNSIGNED NOT NULL,
  unit_id SMALLINT UNSIGNED NOT NULL,
  description VARCHAR(500) NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_inventory_items_code (item_code),
  KEY ix_inventory_items_category_name (category_id, item_name),
  CONSTRAINT fk_inventory_items_category FOREIGN KEY (category_id)
    REFERENCES inventory_categories (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_inventory_items_unit FOREIGN KEY (unit_id)
    REFERENCES inventory_units (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_inventory_items_active CHECK (is_active IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS lab_inventory_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  laboratory_id BIGINT UNSIGNED NOT NULL,
  inventory_item_id BIGINT UNSIGNED NOT NULL,
  minimum_stock DECIMAL(12, 3) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_lab_inventory_location_item (laboratory_id, inventory_item_id),
  KEY ix_lab_inventory_item (inventory_item_id),
  CONSTRAINT fk_lab_inventory_laboratory FOREIGN KEY (laboratory_id)
    REFERENCES laboratories (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_lab_inventory_item FOREIGN KEY (inventory_item_id)
    REFERENCES inventory_items (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_lab_inventory_minimum CHECK (minimum_stock >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS inventory_movement_types (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  movement_code VARCHAR(30) NOT NULL,
  movement_name VARCHAR(80) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_inventory_movement_types_code (movement_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS item_condition_types (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  condition_code VARCHAR(30) NOT NULL,
  condition_name VARCHAR(80) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_item_condition_types_code (condition_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS loan_statuses (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  status_code VARCHAR(30) NOT NULL,
  status_name VARCHAR(80) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_loan_statuses_code (status_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS lab_loans (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  loan_number VARCHAR(40) NOT NULL,
  requested_by BIGINT UNSIGNED NOT NULL,
  borrower_user_id BIGINT UNSIGNED NULL,
  borrower_student_id BIGINT UNSIGNED NULL,
  borrower_class_group_id BIGINT UNSIGNED NULL,
  status_id SMALLINT UNSIGNED NOT NULL,
  purpose VARCHAR(500) NOT NULL,
  requested_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expected_return_at DATETIME NULL,
  reviewed_by BIGINT UNSIGNED NULL,
  reviewed_at DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_lab_loans_number (loan_number),
  KEY ix_lab_loans_status_time (status_id, requested_at),
  KEY ix_lab_loans_requester_time (requested_by, requested_at),
  CONSTRAINT fk_lab_loans_requester FOREIGN KEY (requested_by)
    REFERENCES users (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_lab_loans_borrower_user FOREIGN KEY (borrower_user_id)
    REFERENCES users (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_lab_loans_borrower_student FOREIGN KEY (borrower_student_id)
    REFERENCES students (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_lab_loans_borrower_class FOREIGN KEY (borrower_class_group_id)
    REFERENCES class_groups (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_lab_loans_status FOREIGN KEY (status_id)
    REFERENCES loan_statuses (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_lab_loans_reviewer FOREIGN KEY (reviewed_by)
    REFERENCES users (id) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT chk_lab_loans_single_borrower CHECK (
    (borrower_user_id IS NOT NULL) +
    (borrower_student_id IS NOT NULL) +
    (borrower_class_group_id IS NOT NULL) = 1
  ),
  CONSTRAINT chk_lab_loans_expected_return CHECK (
    expected_return_at IS NULL OR expected_return_at > requested_at
  )
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS lab_loan_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  loan_id BIGINT UNSIGNED NOT NULL,
  lab_inventory_item_id BIGINT UNSIGNED NOT NULL,
  quantity_requested DECIMAL(12, 3) NOT NULL,
  quantity_approved DECIMAL(12, 3) NULL,
  item_note VARCHAR(500) NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_lab_loan_items_loan_stock (loan_id, lab_inventory_item_id),
  UNIQUE KEY uq_lab_loan_items_id_stock (id, lab_inventory_item_id),
  KEY ix_lab_loan_items_stock (lab_inventory_item_id),
  CONSTRAINT fk_lab_loan_items_loan FOREIGN KEY (loan_id)
    REFERENCES lab_loans (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_lab_loan_items_stock FOREIGN KEY (lab_inventory_item_id)
    REFERENCES lab_inventory_items (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_lab_loan_items_requested CHECK (quantity_requested > 0),
  CONSTRAINT chk_lab_loan_items_approved CHECK (
    quantity_approved IS NULL OR
    (quantity_approved >= 0 AND quantity_approved <= quantity_requested)
  )
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS lab_loan_issues (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  loan_item_id BIGINT UNSIGNED NOT NULL,
  quantity_issued DECIMAL(12, 3) NOT NULL,
  issued_by BIGINT UNSIGNED NOT NULL,
  issued_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  note VARCHAR(500) NULL,
  PRIMARY KEY (id),
  KEY ix_lab_loan_issues_item_time (loan_item_id, issued_at),
  CONSTRAINT fk_lab_loan_issues_item FOREIGN KEY (loan_item_id)
    REFERENCES lab_loan_items (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_lab_loan_issues_user FOREIGN KEY (issued_by)
    REFERENCES users (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_lab_loan_issues_quantity CHECK (quantity_issued > 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS lab_loan_returns (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  issue_id BIGINT UNSIGNED NOT NULL,
  quantity_returned DECIMAL(12, 3) NOT NULL,
  condition_id SMALLINT UNSIGNED NOT NULL,
  processed_by BIGINT UNSIGNED NOT NULL,
  returned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  note VARCHAR(500) NULL,
  PRIMARY KEY (id),
  KEY ix_lab_loan_returns_issue_time (issue_id, returned_at),
  CONSTRAINT fk_lab_loan_returns_issue FOREIGN KEY (issue_id)
    REFERENCES lab_loan_issues (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_lab_loan_returns_condition FOREIGN KEY (condition_id)
    REFERENCES item_condition_types (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_lab_loan_returns_user FOREIGN KEY (processed_by)
    REFERENCES users (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_lab_loan_returns_quantity CHECK (quantity_returned > 0)
) ENGINE=InnoDB;

-- Pergerakan penerimaan/penyesuaian disimpan di ledger. Pergerakan pinjam/kembali
-- dihitung dari transaksi sumber agar jumlah tidak diduplikasi.
CREATE TABLE IF NOT EXISTS inventory_movements (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  lab_inventory_item_id BIGINT UNSIGNED NOT NULL,
  movement_type_id SMALLINT UNSIGNED NOT NULL,
  quantity_change DECIMAL(12, 3) NOT NULL,
  recorded_by BIGINT UNSIGNED NOT NULL,
  occurred_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  reference_number VARCHAR(80) NULL,
  note VARCHAR(500) NULL,
  PRIMARY KEY (id),
  KEY ix_inventory_movements_stock_time (lab_inventory_item_id, occurred_at),
  KEY ix_inventory_movements_type_time (movement_type_id, occurred_at),
  CONSTRAINT fk_inventory_movements_stock FOREIGN KEY (lab_inventory_item_id)
    REFERENCES lab_inventory_items (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_inventory_movements_type FOREIGN KEY (movement_type_id)
    REFERENCES inventory_movement_types (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_inventory_movements_user FOREIGN KEY (recorded_by)
    REFERENCES users (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_inventory_movements_nonzero CHECK (quantity_change <> 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS lab_schedule_statuses (
  id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  status_code VARCHAR(30) NOT NULL,
  status_name VARCHAR(80) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_lab_schedule_statuses_code (status_code)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS lab_schedules (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  laboratory_id BIGINT UNSIGNED NOT NULL,
  teacher_id BIGINT UNSIGNED NOT NULL,
  class_group_id BIGINT UNSIGNED NULL,
  status_id SMALLINT UNSIGNED NOT NULL,
  activity_name VARCHAR(160) NOT NULL,
  purpose VARCHAR(500) NULL,
  starts_at DATETIME NOT NULL,
  ends_at DATETIME NOT NULL,
  created_by BIGINT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY ix_lab_schedules_lab_time (laboratory_id, starts_at, ends_at),
  KEY ix_lab_schedules_teacher_time (teacher_id, starts_at),
  KEY ix_lab_schedules_class_time (class_group_id, starts_at),
  KEY ix_lab_schedules_status_time (status_id, starts_at),
  CONSTRAINT fk_lab_schedules_lab FOREIGN KEY (laboratory_id)
    REFERENCES laboratories (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_lab_schedules_teacher FOREIGN KEY (teacher_id)
    REFERENCES teachers (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_lab_schedules_class FOREIGN KEY (class_group_id)
    REFERENCES class_groups (id) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_lab_schedules_status FOREIGN KEY (status_id)
    REFERENCES lab_schedule_statuses (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_lab_schedules_creator FOREIGN KEY (created_by)
    REFERENCES users (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_lab_schedules_time CHECK (ends_at > starts_at)
) ENGINE=InnoDB;

-- Nilai referensi awal; akun dan data sekolah tidak dibuat dengan kredensial contoh.
INSERT IGNORE INTO roles (role_code, role_name, description) VALUES
  ('admin', 'Administrator', 'Mengelola data dan pengaturan sekolah'),
  ('teacher', 'Guru', 'Mengelola kelas dan absensi yang ditugaskan'),
  ('lab_officer', 'Petugas Laboratorium', 'Mengelola layanan laboratorium'),
  ('guardian', 'Orang Tua/Wali', 'Akun pendaftaran mandiri untuk orang tua atau wali siswa');

INSERT IGNORE INTO permissions (permission_code, permission_name) VALUES
  ('dashboard.view', 'Melihat dashboard'),
  ('teacher.manage', 'Mengelola data guru'),
  ('student.manage', 'Mengelola data siswa'),
  ('class.manage', 'Mengelola kelas dan penempatan'),
  ('academic_year.manage', 'Mengelola tahun ajaran'),
  ('attendance.view', 'Melihat absensi'),
  ('attendance.manage', 'Mengelola absensi'),
  ('class.view', 'Melihat kelas yang ditugaskan'),
  ('student.view', 'Melihat siswa di kelas yang ditugaskan'),
  ('user.manage', 'Mengelola akun dan role'),
  ('notification.view', 'Melihat notifikasi'),
  ('profile.manage', 'Mengelola profil sendiri'),
  ('audit.view', 'Melihat log aktivitas'),
  ('laboratory.manage', 'Mengelola data laboratorium'),
  ('inventory.manage', 'Mengelola inventaris'),
  ('loan.manage', 'Mengelola peminjaman dan pengembalian'),
  ('lab_schedule.manage', 'Mengelola jadwal laboratorium'),
  ('lab_report.view', 'Melihat laporan laboratorium');

INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r CROSS JOIN permissions p
WHERE r.role_code = 'admin';

INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
CROSS JOIN permissions p
WHERE r.role_code = 'teacher'
  AND p.permission_code IN (
    'dashboard.view', 'class.view', 'student.view',
    'attendance.view', 'attendance.manage',
    'notification.view', 'profile.manage'
  );

INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
CROSS JOIN permissions p
WHERE r.role_code = 'lab_officer'
  AND p.permission_code IN (
    'dashboard.view', 'notification.view', 'profile.manage',
    'laboratory.manage', 'inventory.manage', 'loan.manage',
    'lab_schedule.manage', 'lab_report.view'
  );

INSERT IGNORE INTO student_statuses (status_code, status_name) VALUES
  ('active', 'Aktif'),
  ('inactive', 'Tidak Aktif'),
  ('graduated', 'Lulus');

INSERT IGNORE INTO enrollment_statuses (status_code, status_name) VALUES
  ('enrolled', 'Terdaftar'),
  ('transferred', 'Pindah'),
  ('withdrawn', 'Mengundurkan Diri'),
  ('completed', 'Selesai');

INSERT IGNORE INTO grade_levels (grade_number, grade_name) VALUES
  (1, 'Kelas 1'), (2, 'Kelas 2'), (3, 'Kelas 3'),
  (4, 'Kelas 4'), (5, 'Kelas 5'), (6, 'Kelas 6');

INSERT IGNORE INTO room_types (type_code, type_name) VALUES
  ('classroom', 'Ruang Kelas'),
  ('laboratory', 'Laboratorium'),
  ('other', 'Ruang Lainnya');

INSERT IGNORE INTO attendance_session_statuses (status_code, status_name) VALUES
  ('draft', 'Draft'),
  ('submitted', 'Dikirim'),
  ('locked', 'Dikunci');

INSERT IGNORE INTO attendance_statuses (status_code, status_name) VALUES
  ('present', 'Hadir'),
  ('permission', 'Izin'),
  ('sick', 'Sakit'),
  ('absent', 'Alpa');

INSERT IGNORE INTO notification_types (type_code, type_name) VALUES
  ('system', 'Informasi Sistem'),
  ('attendance', 'Absensi'),
  ('laboratory', 'Laboratorium');

INSERT IGNORE INTO audit_actions (action_code, action_name) VALUES
  ('create', 'Membuat data'),
  ('update', 'Mengubah data'),
  ('delete', 'Menghapus data'),
  ('login', 'Masuk'),
  ('logout', 'Keluar'),
  ('export', 'Mengekspor data');

INSERT IGNORE INTO audit_entity_types (entity_code, entity_name) VALUES
  ('user', 'Pengguna'),
  ('teacher', 'Guru'),
  ('student', 'Siswa'),
  ('class_group', 'Kelas'),
  ('attendance', 'Absensi'),
  ('inventory_item', 'Barang Inventaris'),
  ('lab_loan', 'Peminjaman Laboratorium'),
  ('lab_schedule', 'Jadwal Laboratorium');

INSERT IGNORE INTO inventory_categories (category_code, category_name) VALUES
  ('equipment', 'Peralatan'),
  ('consumable', 'Bahan Habis Pakai'),
  ('other', 'Lainnya');

INSERT IGNORE INTO inventory_units (unit_code, unit_name) VALUES
  ('pcs', 'Buah'),
  ('box', 'Kotak'),
  ('set', 'Set'),
  ('kg', 'Kilogram'),
  ('liter', 'Liter');

INSERT IGNORE INTO inventory_movement_types (movement_code, movement_name) VALUES
  ('receipt', 'Barang Masuk'),
  ('adjustment_in', 'Penyesuaian Masuk'),
  ('adjustment_out', 'Penyesuaian Keluar');

INSERT IGNORE INTO item_condition_types (condition_code, condition_name) VALUES
  ('good', 'Baik'),
  ('damaged', 'Rusak'),
  ('incomplete', 'Tidak Lengkap');

INSERT IGNORE INTO loan_statuses (status_code, status_name) VALUES
  ('requested', 'Diajukan'),
  ('approved', 'Disetujui'),
  ('partially_issued', 'Sebagian Diserahkan'),
  ('issued', 'Dipinjam'),
  ('partially_returned', 'Sebagian Dikembalikan'),
  ('returned', 'Dikembalikan'),
  ('rejected', 'Ditolak'),
  ('cancelled', 'Dibatalkan');

INSERT IGNORE INTO lab_schedule_statuses (status_code, status_name) VALUES
  ('requested', 'Diajukan'),
  ('approved', 'Disetujui'),
  ('completed', 'Selesai'),
  ('cancelled', 'Dibatalkan');

-- View ringkasan; sumber kebenaran tetap tabel transaksi.
CREATE OR REPLACE VIEW v_lab_inventory_stock AS
SELECT
  li.id AS lab_inventory_item_id,
  l.lab_code,
  l.lab_name,
  i.item_code,
  i.item_name,
  u.unit_code,
  u.unit_name,
  li.minimum_stock,
  COALESCE(SUM(movements.quantity_change), 0) AS available_stock
FROM lab_inventory_items li
JOIN laboratories l ON l.id = li.laboratory_id
JOIN inventory_items i ON i.id = li.inventory_item_id
JOIN inventory_units u ON u.id = i.unit_id
LEFT JOIN (
  SELECT lab_inventory_item_id, quantity_change
  FROM inventory_movements
  UNION ALL
  SELECT lli.lab_inventory_item_id, -issue.quantity_issued
  FROM lab_loan_issues issue
  JOIN lab_loan_items lli ON lli.id = issue.loan_item_id
  UNION ALL
  SELECT lli.lab_inventory_item_id, return_item.quantity_returned
  FROM lab_loan_returns return_item
  JOIN lab_loan_issues issue ON issue.id = return_item.issue_id
  JOIN lab_loan_items lli ON lli.id = issue.loan_item_id
) movements ON movements.lab_inventory_item_id = li.id
GROUP BY
  li.id, l.lab_code, l.lab_name, i.item_code, i.item_name,
  u.unit_code, u.unit_name, li.minimum_stock;

CREATE OR REPLACE VIEW v_attendance_daily_summary AS
SELECT
  s.id AS attendance_session_id,
  s.class_group_id,
  s.attendance_date,
  ss.status_code AS session_status,
  COUNT(ar.student_enrollment_id) AS students_marked,
  COALESCE(SUM(CASE WHEN ast.status_code = 'present' THEN 1 ELSE 0 END), 0) AS present_count,
  COALESCE(SUM(CASE WHEN ast.status_code = 'permission' THEN 1 ELSE 0 END), 0) AS permission_count,
  COALESCE(SUM(CASE WHEN ast.status_code = 'sick' THEN 1 ELSE 0 END), 0) AS sick_count,
  COALESCE(SUM(CASE WHEN ast.status_code = 'absent' THEN 1 ELSE 0 END), 0) AS absent_count
FROM attendance_sessions s
JOIN attendance_session_statuses ss ON ss.id = s.status_id
LEFT JOIN attendance_records ar ON ar.attendance_session_id = s.id
LEFT JOIN attendance_statuses ast ON ast.id = ar.attendance_status_id
GROUP BY s.id, s.class_group_id, s.attendance_date, ss.status_code;

CREATE OR REPLACE VIEW v_lab_loan_item_balances AS
SELECT
  li.id AS loan_item_id,
  li.loan_id,
  li.lab_inventory_item_id,
  li.quantity_requested,
  li.quantity_approved,
  COALESCE((
    SELECT SUM(issue.quantity_issued)
    FROM lab_loan_issues issue
    WHERE issue.loan_item_id = li.id
  ), 0) AS quantity_issued,
  COALESCE((
    SELECT SUM(return_item.quantity_returned)
    FROM lab_loan_returns return_item
    JOIN lab_loan_issues issue ON issue.id = return_item.issue_id
    WHERE issue.loan_item_id = li.id
  ), 0) AS quantity_returned,
  COALESCE((
    SELECT SUM(issue.quantity_issued)
    FROM lab_loan_issues issue
    WHERE issue.loan_item_id = li.id
  ), 0) - COALESCE((
    SELECT SUM(return_item.quantity_returned)
    FROM lab_loan_returns return_item
    JOIN lab_loan_issues issue ON issue.id = return_item.issue_id
    WHERE issue.loan_item_id = li.id
  ), 0) AS quantity_outstanding
FROM lab_loan_items li;