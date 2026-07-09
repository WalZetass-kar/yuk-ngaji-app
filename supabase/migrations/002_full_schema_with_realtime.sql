-- =============================================
-- YUK NGAJI - Notification Schema (Realtime)
-- Politeknik LP3I Pekanbaru
-- =============================================
-- Jalankan file ini SETELAH 001_initial_schema.sql
-- Jika sudah jalankan 001 sebelumnya, cukup jalankan file ini saja
-- untuk update notification system ke Supabase Realtime

-- =============================================
-- 1. DROP TABLE LAMA (jika ada)
-- =============================================

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users CASCADE;
DROP FUNCTION IF EXISTS handle_new_user() CASCADE;
DROP FUNCTION IF EXISTS calculate_user_progress(UUID, UUID) CASCADE;
DROP FUNCTION IF EXISTS update_updated_at() CASCADE;

DROP TABLE IF EXISTS notifications CASCADE;
DROP TABLE IF EXISTS reports CASCADE;
DROP TABLE IF EXISTS settings CASCADE;
DROP TABLE IF EXISTS progress CASCADE;
DROP TABLE IF EXISTS juz_assignments CASCADE;
DROP TABLE IF EXISTS announcements CASCADE;
DROP TABLE IF EXISTS periods CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS groups CASCADE;

DROP TYPE IF EXISTS notification_type CASCADE;
DROP TYPE IF EXISTS juz_status CASCADE;
DROP TYPE IF EXISTS period_status CASCADE;
DROP TYPE IF EXISTS user_role CASCADE;

-- =============================================
-- 2. ENUM TYPES
-- =============================================

CREATE TYPE user_role AS ENUM ('user', 'admin', 'super_admin');
CREATE TYPE period_status AS ENUM ('upcoming', 'active', 'completed');
CREATE TYPE juz_status AS ENUM ('belum_siap', 'siap_mengaji', 'selesai', 'belum_lapor');
CREATE TYPE notification_type AS ENUM ('period_start', 'juz_assigned', 'reminder', 'deadline', 'announcement', 'report_confirmed', 'data_changed');

-- =============================================
-- 3. TABLES
-- =============================================

-- Groups
CREATE TABLE groups (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Users
CREATE TABLE users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email VARCHAR(255) UNIQUE NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    nim VARCHAR(20) UNIQUE,
    phone VARCHAR(20),
    role user_role DEFAULT 'user',
    group_id UUID REFERENCES groups(id) ON DELETE SET NULL,
    avatar_url TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Periods
CREATE TABLE periods (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    week_number INTEGER NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status period_status DEFAULT 'upcoming',
    start_day VARCHAR(20) DEFAULT 'Kamis',
    end_day VARCHAR(20) DEFAULT 'Jumat',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Juz Assignments
CREATE TABLE juz_assignments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    period_id UUID NOT NULL REFERENCES periods(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    juz_number INTEGER NOT NULL CHECK (juz_number >= 1 AND juz_number <= 30),
    week_number INTEGER NOT NULL DEFAULT 1,
    status juz_status DEFAULT 'belum_siap',
    ready_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    proof_url TEXT,
    admin_note TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(period_id, user_id)
);

-- Progress
CREATE TABLE progress (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    period_id UUID NOT NULL REFERENCES periods(id) ON DELETE CASCADE,
    total_juz INTEGER DEFAULT 0,
    completed_juz INTEGER DEFAULT 0,
    percentage DECIMAL(5,2) DEFAULT 0.00,
    total_weeks INTEGER DEFAULT 0,
    completed_weeks INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, period_id)
);

-- Announcements
CREATE TABLE announcements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    author_id UUID REFERENCES users(id) ON DELETE SET NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- 4. NOTIFICATIONS (Supabase Realtime)
-- =============================================

CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    body TEXT NOT NULL,
    type notification_type DEFAULT 'announcement',
    is_read BOOLEAN DEFAULT FALSE,
    data JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable Realtime untuk tabel notifications
ALTER PUBLICATION supabase_realtime ADD TABLE notifications;

-- Index untuk performa query notifikasi
CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_is_read ON notifications(is_read);
CREATE INDEX idx_notifications_created_at ON notifications(created_at DESC);

-- Reports
CREATE TABLE reports (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    period_id UUID REFERENCES periods(id) ON DELETE CASCADE,
    generated_by UUID REFERENCES users(id) ON DELETE SET NULL,
    report_type VARCHAR(50) NOT NULL,
    file_url TEXT,
    summary JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Settings
CREATE TABLE settings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    key VARCHAR(100) UNIQUE NOT NULL,
    value TEXT NOT NULL,
    description TEXT,
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- 5. INDEXES
-- =============================================

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_nim ON users(nim);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_group_id ON users(group_id);
CREATE INDEX idx_juz_assignments_period_id ON juz_assignments(period_id);
CREATE INDEX idx_juz_assignments_user_id ON juz_assignments(user_id);
CREATE INDEX idx_juz_assignments_status ON juz_assignments(status);
CREATE INDEX idx_progress_user_id ON progress(user_id);
CREATE INDEX idx_announcements_is_active ON announcements(is_active);
CREATE INDEX idx_periods_status ON periods(status);

-- =============================================
-- 6. FUNCTIONS & TRIGGERS
-- =============================================

-- Auto-update updated_at
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trigger_periods_updated_at
    BEFORE UPDATE ON periods
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trigger_juz_assignments_updated_at
    BEFORE UPDATE ON juz_assignments
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trigger_progress_updated_at
    BEFORE UPDATE ON progress
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trigger_announcements_updated_at
    BEFORE UPDATE ON announcements
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trigger_settings_updated_at
    BEFORE UPDATE ON settings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- Auto-create profile on signup
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
DECLARE
    user_role_val user_role := 'user';
    user_name TEXT;
BEGIN
    -- Ambil role dari metadata, default 'user'
    IF NEW.raw_user_meta_data ? 'role' THEN
        BEGIN
            user_role_val := (NEW.raw_user_meta_data->>'role')::user_role;
        EXCEPTION WHEN OTHERS THEN
            user_role_val := 'user';
        END;
    END IF;

    -- Ambil nama dari metadata atau dari email
    user_name := COALESCE(
        NEW.raw_user_meta_data->>'full_name',
        NEW.raw_user_meta_data->>'name',
        split_part(NEW.email, '@', 1)
    );

    INSERT INTO public.users (id, email, full_name, role)
    VALUES (NEW.id, NEW.email, user_name, user_role_val)
    ON CONFLICT (id) DO NOTHING;

    RETURN NEW;
EXCEPTION WHEN OTHERS THEN
    -- Jika gagal insert ke users table, tetap return NEW
    -- agar user tetap bisa login
    RAISE WARNING 'handle_new_user: %', SQLERRM;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- Calculate user progress
CREATE OR REPLACE FUNCTION calculate_user_progress(p_user_id UUID, p_period_id UUID)
RETURNS VOID AS $$
DECLARE
    total INTEGER;
    completed INTEGER;
    total_weeks INTEGER;
    completed_weeks INTEGER;
BEGIN
    SELECT COUNT(*) INTO total
    FROM juz_assignments
    WHERE user_id = p_user_id AND period_id = p_period_id;

    SELECT COUNT(*) INTO completed
    FROM juz_assignments
    WHERE user_id = p_user_id AND period_id = p_period_id AND status = 'selesai';

    SELECT COUNT(DISTINCT ja.period_id) INTO total_weeks
    FROM juz_assignments ja
    WHERE ja.user_id = p_user_id;

    SELECT COUNT(DISTINCT ja.period_id) INTO completed_weeks
    FROM juz_assignments ja
    WHERE ja.user_id = p_user_id
    AND NOT EXISTS (
        SELECT 1 FROM juz_assignments ja2
        WHERE ja2.user_id = p_user_id
        AND ja2.period_id = ja.period_id
        AND ja2.status != 'selesai'
    );

    INSERT INTO progress (user_id, period_id, total_juz, completed_juz, percentage, total_weeks, completed_weeks)
    VALUES (p_user_id, p_period_id, total, completed,
            CASE WHEN total > 0 THEN (completed::DECIMAL / total * 100) ELSE 0 END,
            total_weeks, completed_weeks)
    ON CONFLICT (user_id, period_id)
    DO UPDATE SET
        total_juz = EXCLUDED.total_juz,
        completed_juz = EXCLUDED.completed_juz,
        percentage = EXCLUDED.percentage,
        total_weeks = EXCLUDED.total_weeks,
        completed_weeks = EXCLUDED.completed_weeks;
END;
$$ LANGUAGE plpgsql;

-- =============================================
-- 7. ROW LEVEL SECURITY
-- =============================================

ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE periods ENABLE ROW LEVEL SECURITY;
ALTER TABLE juz_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE settings ENABLE ROW LEVEL SECURITY;

-- Users policies
CREATE POLICY "Users can view own profile" ON users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Admins can view all users" ON users
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'super_admin'))
    );

CREATE POLICY "Super admins can manage users" ON users
    FOR ALL USING (
        EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'super_admin')
    );

CREATE POLICY "Admins can update users" ON users
    FOR UPDATE USING (
        EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'super_admin'))
    );

-- Groups policies
CREATE POLICY "Authenticated users can view groups" ON groups
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Super admins can manage groups" ON groups
    FOR ALL USING (
        EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'super_admin')
    );

-- Periods policies
CREATE POLICY "Authenticated users can view periods" ON periods
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Super admins can manage periods" ON periods
    FOR ALL USING (
        EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'super_admin')
    );

-- Juz assignments policies
CREATE POLICY "Users can view own assignments" ON juz_assignments
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Admins can view all assignments" ON juz_assignments
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'super_admin'))
    );

CREATE POLICY "Users can update own assignments" ON juz_assignments
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Admins can manage assignments" ON juz_assignments
    FOR ALL USING (
        EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'super_admin'))
    );

-- Progress policies
CREATE POLICY "Users can view own progress" ON progress
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Admins can view all progress" ON progress
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'super_admin'))
    );

CREATE POLICY "System can manage progress" ON progress
    FOR ALL USING (
        EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'super_admin'))
    );

-- Announcements policies
CREATE POLICY "Authenticated users can view active announcements" ON announcements
    FOR SELECT USING (auth.role() = 'authenticated' AND is_active = TRUE);

CREATE POLICY "Admins can manage announcements" ON announcements
    FOR ALL USING (
        EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'super_admin'))
    );

-- Notifications policies (Realtime)
CREATE POLICY "Users can view own notifications" ON notifications
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can update own notifications" ON notifications
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Service role can insert notifications" ON notifications
    FOR INSERT WITH CHECK (true);

CREATE POLICY "Authenticated users can insert notifications" ON notifications
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- Reports policies
CREATE POLICY "Admins can view reports" ON reports
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role IN ('admin', 'super_admin'))
    );

CREATE POLICY "Super admins can manage reports" ON reports
    FOR ALL USING (
        EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'super_admin')
    );

-- Settings policies
CREATE POLICY "Authenticated users can view settings" ON settings
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Super admins can manage settings" ON settings
    FOR ALL USING (
        EXISTS (SELECT 1 FROM users WHERE id = auth.uid() AND role = 'super_admin')
    );

-- =============================================
-- 8. INITIAL SETTINGS
-- =============================================

INSERT INTO settings (key, value, description) VALUES
    ('start_day', 'Kamis', 'Hari mulai kegiatan mengaji'),
    ('end_day', 'Jumat', 'Hari selesai kegiatan mengaji'),
    ('assignment_method', 'automatic', 'Metode pembagian juz (automatic/manual/random)'),
    ('proof_status', 'optional', 'Status upload bukti (required/optional/disabled)'),
    ('organization_name', 'Politeknik LP3I Pekanbaru', 'Nama organisasi'),
    ('notification_template_period_start', 'Periode mengaji minggu ke-{week} telah dimulai!', 'Template notifikasi periode mulai'),
    ('notification_template_juz_assigned', 'Anda mendapat tugas membaca Juz {juz}', 'Template notifikasi pembagian juz'),
    ('notification_template_reminder', 'Jangan lupa mengaji ya! Tugas Anda: Juz {juz}', 'Template notifikasi pengingat'),
    ('notification_template_deadline', 'Batas waktu mengaji tinggal {hours} jam lagi!', 'Template notifikasi batas waktu');

-- =============================================
-- 9. SAMPLE DATA
-- =============================================

INSERT INTO groups (name, description) VALUES
    ('Kelompok A', 'Kelompok mengaji A'),
    ('Kelompok B', 'Kelompok mengaji B'),
    ('Kelompok C', 'Kelompok mengaji C');

-- =============================================
-- SELESAI
-- =============================================
-- Schema ini sudah termasuk:
-- ✓ Supabase Realtime untuk notifications
-- ✓ Tanpa Firebase (murni Supabase)
-- ✓ Enum status Indonesia (belum_siap, siap_mengaji, selesai, belum_lapor)
-- ✓ Kolom week_number di juz_assignments
-- ✓ RLS policies untuk semua tabel
-- ✓ Trigger auto updated_at
-- ✓ Auto-create profile saat signup
-- ✓ Fungsi calculate_user_progress
