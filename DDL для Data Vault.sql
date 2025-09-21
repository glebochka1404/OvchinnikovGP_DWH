-- Data Vault DDL (PostgreSQL)

-- =====================
-- ========= HUBS ======
-- =====================

-- HUB: applicant (кандидат)
CREATE TABLE dv.hub_applicant (
  hub_applicant_hashkey VARCHAR(64) PRIMARY KEY,      -- SHA256 hex от business key (например passport_number или national_id)
  applicant_business_key VARCHAR(200) NOT NULL,       -- человеческий business key
  load_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  record_source VARCHAR(100) NULL
);

-- HUB: application (заявление)
CREATE TABLE dv.hub_application (
  hub_application_hashkey VARCHAR(64) PRIMARY KEY,
  application_business_key VARCHAR(200) NOT NULL,     -- номер/идентификатор заявления
  load_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  record_source VARCHAR(100) NULL
);

-- HUB: exam (экзамен)
CREATE TABLE dv.hub_exam (
  hub_exam_hashkey VARCHAR(64) PRIMARY KEY,
  exam_business_key VARCHAR(200) NOT NULL,            -- например: application_business_key|exam_type|scheduled_at
  load_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  record_source VARCHAR(100) NULL
);

-- HUB: instructor (инструктор / экзаменатор)
CREATE TABLE dv.hub_instructor (
  hub_instructor_hashkey VARCHAR(64) PRIMARY KEY,
  instructor_business_key VARCHAR(200) NOT NULL,      -- например: license_number или personnel_id
  load_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  record_source VARCHAR(100) NULL
);

-- =====================
-- ======= LINKS =======
-- =====================

-- LINK: application <-> applicant
CREATE TABLE dv.link_application_applicant (
  link_application_applicant_hashkey VARCHAR(64) PRIMARY KEY,
  hub_application_hashkey VARCHAR(64) NOT NULL REFERENCES dv.hub_application(hub_application_hashkey) ON DELETE CASCADE,
  hub_applicant_hashkey VARCHAR(64) NOT NULL REFERENCES dv.hub_applicant(hub_applicant_hashkey) ON DELETE CASCADE,
  load_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  record_source VARCHAR(100) NULL
);

-- LINK: application <-> exam
CREATE TABLE dv.link_application_exam (
  link_application_exam_hashkey VARCHAR(64) PRIMARY KEY,
  hub_application_hashkey VARCHAR(64) NOT NULL REFERENCES dv.hub_application(hub_application_hashkey) ON DELETE CASCADE,
  hub_exam_hashkey VARCHAR(64) NOT NULL REFERENCES dv.hub_exam(hub_exam_hashkey) ON DELETE CASCADE,
  load_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  record_source VARCHAR(100) NULL
);

-- LINK: exam <-> instructor (кто проводил/оценивал экзамен)
CREATE TABLE dv.link_exam_instructor (
  link_exam_instructor_hashkey VARCHAR(64) PRIMARY KEY,
  hub_exam_hashkey VARCHAR(64) NOT NULL REFERENCES dv.hub_exam(hub_exam_hashkey) ON DELETE CASCADE,
  hub_instructor_hashkey VARCHAR(64) NOT NULL REFERENCES dv.hub_instructor(hub_instructor_hashkey) ON DELETE CASCADE,
  role VARCHAR(50) NULL,      -- например 'examiner' или 'assistant'
  load_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  record_source VARCHAR(100) NULL
);

-- LINK: application <-> payment (платежи привязанные к заявлению)
CREATE TABLE dv.link_application_payment (
  link_application_payment_hashkey VARCHAR(64) PRIMARY KEY,
  hub_application_hashkey VARCHAR(64) NOT NULL REFERENCES dv.hub_application(hub_application_hashkey) ON DELETE CASCADE,
  payment_business_key VARCHAR(200) NOT NULL,  -- например external transaction id или payment id
  load_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  record_source VARCHAR(100) NULL
);

-- LINK: application <-> training (занятия/курсы)
CREATE TABLE dv.link_application_training (
  link_application_training_hashkey VARCHAR(64) PRIMARY KEY,
  hub_application_hashkey VARCHAR(64) NOT NULL REFERENCES dv.hub_application(hub_application_hashkey) ON DELETE CASCADE,
  training_business_key VARCHAR(200) NOT NULL,  -- например course_id из source
  load_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  record_source VARCHAR(100) NULL
);

-- =====================
-- ===== SATELLITES ====
-- =====================

-- SAT: подробности кандидата (атрибуты hub_applicant)
CREATE TABLE dv.sat_applicant_detail (
  sat_applicant_detail_id BIGSERIAL PRIMARY KEY,
  hub_applicant_hashkey VARCHAR(64) NOT NULL REFERENCES dv.hub_applicant(hub_applicant_hashkey) ON DELETE CASCADE,
  first_name VARCHAR(100) NULL,
  last_name VARCHAR(100) NULL,
  middle_name VARCHAR(100) NULL,
  birth_date DATE NULL,
  passport_number VARCHAR(100) NULL,
  phone VARCHAR(50) NULL,
  email VARCHAR(150) NULL,
  address TEXT NULL,
  load_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  record_source VARCHAR(100) NULL,
  valid_from TIMESTAMPTZ NOT NULL DEFAULT now(),
  valid_to TIMESTAMPTZ NULL,
  CONSTRAINT chk_sat_applicant_dates CHECK (valid_to IS NULL OR valid_to >= valid_from)
);

-- SAT: подробности заявления (атрибуты hub_application)
CREATE TABLE dv.sat_application_detail (
  sat_application_detail_id BIGSERIAL PRIMARY KEY,
  hub_application_hashkey VARCHAR(64) NOT NULL REFERENCES dv.hub_application(hub_application_hashkey) ON DELETE CASCADE,
  school_name VARCHAR(200) NULL,
  desired_license_category VARCHAR(10) NULL,
  applied_at TIMESTAMPTZ NULL,
  status_code VARCHAR(50) NULL,
  notes TEXT NULL,
  load_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  record_source VARCHAR(100) NULL,
  valid_from TIMESTAMPTZ NOT NULL DEFAULT now(),
  valid_to TIMESTAMPTZ NULL,
  CONSTRAINT chk_sat_application_category CHECK (desired_license_category IS NULL OR desired_license_category ~ '^[A-Z]{1,3}$')
);

-- SAT: результаты экзамена (атрибуты hub_exam)
CREATE TABLE dv.sat_exam_result (
  sat_exam_result_id BIGSERIAL PRIMARY KEY,
  hub_exam_hashkey VARCHAR(64) NOT NULL REFERENCES dv.hub_exam(hub_exam_hashkey) ON DELETE CASCADE,
  exam_type VARCHAR(50) NULL CHECK (exam_type IN ('theory','practical','internal')), -- допускаемые значения
  scheduled_at TIMESTAMPTZ NULL,
  passed BOOLEAN NULL,
  score NUMERIC(5,2) NULL CHECK (score IS NULL OR (score >= 0 AND score <= 100)),
  examiner_notes TEXT NULL,
  load_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  record_source VARCHAR(100) NULL,
  valid_from TIMESTAMPTZ NOT NULL DEFAULT now(),
  valid_to TIMESTAMPTZ NULL
);

-- SAT: инструктор/экзаменатор (атрибуты hub_instructor)
CREATE TABLE dv.sat_instructor_detail (
  sat_instructor_detail_id BIGSERIAL PRIMARY KEY,
  hub_instructor_hashkey VARCHAR(64) NOT NULL REFERENCES dv.hub_instructor(hub_instructor_hashkey) ON DELETE CASCADE,
  first_name VARCHAR(100) NULL,
  last_name VARCHAR(100) NULL,
  license_number VARCHAR(100) NULL,
  school_name VARCHAR(200) NULL,
  phone VARCHAR(50) NULL,
  load_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  record_source VARCHAR(100) NULL,
  valid_from TIMESTAMPTZ NOT NULL DEFAULT now(),
  valid_to TIMESTAMPTZ NULL
);

-- SAT: платежи (атрибуты link_application_payment — относится к связи)
CREATE TABLE dv.sat_payment_detail (
  sat_payment_detail_id BIGSERIAL PRIMARY KEY,
  link_application_payment_hashkey VARCHAR(64) NOT NULL REFERENCES dv.link_application_payment(link_application_payment_hashkey) ON DELETE CASCADE,
  amount NUMERIC(12,2) NOT NULL CHECK (amount > 0),
  paid_at TIMESTAMPTZ NULL,
  method_code VARCHAR(50) NULL,
  transaction_id VARCHAR(200) NULL,
  load_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  record_source VARCHAR(100) NULL,
  valid_from TIMESTAMPTZ NOT NULL DEFAULT now(),
  valid_to TIMESTAMPTZ NULL
);

-- SAT: занятия/курсы (атрибуты link_application_training)
CREATE TABLE dv.sat_training_detail (
  sat_training_detail_id BIGSERIAL PRIMARY KEY,
  link_application_training_hashkey VARCHAR(64) NOT NULL REFERENCES dv.link_application_training(link_application_training_hashkey) ON DELETE CASCADE,
  instructor_hashkey VARCHAR(64) NULL, -- если известен соответствующий instructor hub
  course_date TIMESTAMPTZ NULL,
  duration_minutes INT NULL CHECK (duration_minutes IS NULL OR duration_minutes > 0),
  topic VARCHAR(200) NULL,
  load_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  record_source VARCHAR(100) NULL,
  valid_from TIMESTAMPTZ NOT NULL DEFAULT now(),
  valid_to TIMESTAMPTZ NULL
);

-- =====================
-- ===== INDEXES =======
-- =====================

-- Индексы для ускорения lookups (рекомендуется)
CREATE INDEX IF NOT EXISTS idx_hub_applicant_bk ON dv.hub_applicant(applicant_business_key);
CREATE INDEX IF NOT EXISTS idx_hub_application_bk ON dv.hub_application(application_business_key);
CREATE INDEX IF NOT EXISTS idx_hub_exam_bk ON dv.hub_exam(exam_business_key);
CREATE INDEX IF NOT EXISTS idx_hub_instructor_bk ON dv.hub_instructor(instructor_business_key);

CREATE INDEX IF NOT EXISTS idx_link_applicant_app ON dv.link_application_applicant(hub_application_hashkey);
CREATE INDEX IF NOT EXISTS idx_link_app_exam_app ON dv.link_application_exam(hub_application_hashkey);
CREATE INDEX IF NOT EXISTS idx_link_exam_instructor_exam ON dv.link_exam_instructor(hub_exam_hashkey);
CREATE INDEX IF NOT EXISTS idx_link_app_payment_app ON dv.link_application_payment(hub_application_hashkey);
CREATE INDEX IF NOT EXISTS idx_link_app_training_app ON dv.link_application_training(hub_application_hashkey);

CREATE INDEX IF NOT EXISTS idx_sat_applicant_hk ON dv.sat_applicant_detail(hub_applicant_hashkey);
CREATE INDEX IF NOT EXISTS idx_sat_application_hk ON dv.sat_application_detail(hub_application_hashkey);
CREATE INDEX IF NOT EXISTS idx_sat_exam_hk ON dv.sat_exam_result(hub_exam_hashkey);
CREATE INDEX IF NOT EXISTS idx_sat_instructor_hk ON dv.sat_instructor_detail(hub_instructor_hashkey);
CREATE INDEX IF NOT EXISTS idx_sat_payment_link ON dv.sat_payment_detail(link_application_payment_hashkey);
CREATE INDEX IF NOT EXISTS idx_sat_training_link ON dv.sat_training_detail(link_application_training_hashkey);
