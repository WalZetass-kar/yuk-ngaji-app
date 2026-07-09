-- Aktifkan RLS untuk tabel-tabel utama
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE periods ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Kumpulan Policy untuk Tabel USERS
CREATE POLICY "Public profiles are viewable by everyone" ON users FOR SELECT USING (true);
CREATE POLICY "Users can insert their own profile" ON users FOR INSERT WITH CHECK (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON users FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Super admin can update any profile" ON users FOR UPDATE USING (
  (SELECT role FROM users WHERE id = auth.uid()) = 'super_admin'
);
CREATE POLICY "Super admin can delete profile" ON users FOR DELETE USING (
  (SELECT role FROM users WHERE id = auth.uid()) = 'super_admin'
);

-- Kumpulan Policy untuk Tabel ASSIGNMENTS (Setoran Ngaji Mahasiswa)
CREATE POLICY "Admin & Super Admin can read all assignments" ON assignments FOR SELECT USING (
  (SELECT role FROM users WHERE id = auth.uid()) IN ('admin', 'super_admin')
);
CREATE POLICY "Users can read own assignments" ON assignments FOR SELECT USING (user_id = auth.uid());
CREATE POLICY "Users can insert own assignments" ON assignments FOR INSERT WITH CHECK (user_id = auth.uid());
CREATE POLICY "Users can update own assignments" ON assignments FOR UPDATE USING (user_id = auth.uid());
CREATE POLICY "Super admin & admin can update any assignment" ON assignments FOR UPDATE USING (
  (SELECT role FROM users WHERE id = auth.uid()) IN ('admin', 'super_admin')
);

-- Kumpulan Policy untuk Tabel ANNOUNCEMENTS (Pengumuman)
CREATE POLICY "Announcements are viewable by everyone" ON announcements FOR SELECT USING (true);
CREATE POLICY "Admin & Super admin can insert announcements" ON announcements FOR INSERT WITH CHECK (
  (SELECT role FROM users WHERE id = auth.uid()) IN ('admin', 'super_admin')
);
CREATE POLICY "Admin & Super admin can update announcements" ON announcements FOR UPDATE USING (
  (SELECT role FROM users WHERE id = auth.uid()) IN ('admin', 'super_admin')
);
CREATE POLICY "Admin & Super admin can delete announcements" ON announcements FOR DELETE USING (
  (SELECT role FROM users WHERE id = auth.uid()) IN ('admin', 'super_admin')
);

-- Kumpulan Policy untuk Tabel NOTIFICATIONS
CREATE POLICY "Users can read own notifications" ON notifications FOR SELECT USING (user_id = auth.uid());
CREATE POLICY "System/Admin can insert notifications" ON notifications FOR INSERT WITH CHECK (true);
CREATE POLICY "Users can update own notifications (e.g., mark as read)" ON notifications FOR UPDATE USING (user_id = auth.uid());

