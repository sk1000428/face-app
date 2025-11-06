-- Quick Setup for FaceTrack Database
-- Run this in Supabase SQL Editor to get started quickly

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Students table (minimal version for testing)
CREATE TABLE IF NOT EXISTS students (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    clerk_user_id VARCHAR(255) UNIQUE,
    student_id VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    profile_image_url TEXT,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'graduated', 'suspended')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Subjects table
CREATE TABLE IF NOT EXISTS subjects (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    code VARCHAR(20) UNIQUE NOT NULL,
    credits INTEGER DEFAULT 3,
    semester INTEGER,
    description TEXT,
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Exams table
CREATE TABLE IF NOT EXISTS exams (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    subject_id UUID REFERENCES subjects(id),
    exam_date DATE NOT NULL,
    start_time TIME,
    end_time TIME,
    room_number VARCHAR(50),
    max_marks INTEGER DEFAULT 100,
    status VARCHAR(20) DEFAULT 'scheduled',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Announcements table
CREATE TABLE IF NOT EXISTS announcements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    excerpt TEXT,
    category_id UUID,
    author_id VARCHAR(255),
    author_type VARCHAR(20) DEFAULT 'admin',
    target_audience VARCHAR(20) DEFAULT 'all',
    priority VARCHAR(20) DEFAULT 'normal',
    publish_date DATE DEFAULT CURRENT_DATE,
    expiry_date DATE,
    is_published BOOLEAN DEFAULT true,
    is_pinned BOOLEAN DEFAULT false,
    attachment_urls TEXT[],
    tags TEXT[],
    view_count INTEGER DEFAULT 0,
    status VARCHAR(20) DEFAULT 'published',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Announcement categories table
CREATE TABLE IF NOT EXISTS announcement_categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    code VARCHAR(50) UNIQUE NOT NULL,
    color VARCHAR(7) DEFAULT '#3B82F6',
    icon VARCHAR(50),
    description TEXT,
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Calendar events table
CREATE TABLE IF NOT EXISTS calendar_events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    category_id UUID,
    start_date DATE NOT NULL,
    end_date DATE,
    start_time TIME,
    end_time TIME,
    is_all_day BOOLEAN DEFAULT false,
    location VARCHAR(255),
    organizer_id VARCHAR(255),
    organizer_type VARCHAR(20),
    is_recurring BOOLEAN DEFAULT false,
    recurrence_pattern JSONB,
    target_audience VARCHAR(20) DEFAULT 'all',
    is_public BOOLEAN DEFAULT true,
    registration_required BOOLEAN DEFAULT false,
    max_participants INTEGER,
    registration_deadline DATE,
    status VARCHAR(20) DEFAULT 'scheduled',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Event categories table
CREATE TABLE IF NOT EXISTS event_categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    code VARCHAR(50) UNIQUE NOT NULL,
    color VARCHAR(7) DEFAULT '#3B82F6',
    icon VARCHAR(50),
    description TEXT,
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Attendance sessions table
CREATE TABLE IF NOT EXISTS attendance_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    class_id UUID,
    session_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    status VARCHAR(20) DEFAULT 'scheduled',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Attendance records table
CREATE TABLE IF NOT EXISTS attendance_records (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    session_id UUID REFERENCES attendance_sessions(id),
    student_id UUID REFERENCES students(id),
    status VARCHAR(20) DEFAULT 'present' CHECK (status IN ('present', 'absent', 'late', 'excused')),
    marked_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    marked_by VARCHAR(255),
    marking_method VARCHAR(50) DEFAULT 'manual',
    confidence_score DECIMAL(3,2),
    face_image_url TEXT,
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Classes table
CREATE TABLE IF NOT EXISTS classes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    subject_id UUID REFERENCES subjects(id),
    class_code VARCHAR(50) UNIQUE NOT NULL,
    semester INTEGER,
    academic_year VARCHAR(10),
    faculty_id UUID,
    room_number VARCHAR(50),
    schedule_days TEXT[],
    start_time TIME,
    end_time TIME,
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Student attendance summary view
CREATE OR REPLACE VIEW student_attendance_summary AS
SELECT 
    s.id as student_id,
    s.full_name,
    COUNT(ar.id) as total_classes,
    COUNT(CASE WHEN ar.status = 'present' THEN 1 END) as present_count,
    COUNT(CASE WHEN ar.status = 'absent' THEN 1 END) as absent_count,
    COUNT(CASE WHEN ar.status = 'late' THEN 1 END) as late_count,
    COUNT(CASE WHEN ar.status = 'excused' THEN 1 END) as excused_count,
    CASE 
        WHEN COUNT(ar.id) > 0 THEN 
            ROUND((COUNT(CASE WHEN ar.status IN ('present', 'late') THEN 1 END) * 100.0 / COUNT(ar.id)), 2)
        ELSE 0 
    END as attendance_percentage
FROM students s
LEFT JOIN attendance_records ar ON s.id = ar.student_id
GROUP BY s.id, s.full_name;

-- User settings table
CREATE TABLE IF NOT EXISTS user_settings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id VARCHAR(255) NOT NULL,
    user_type VARCHAR(20) DEFAULT 'student',
    setting_key VARCHAR(100) NOT NULL,
    setting_value JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, user_type, setting_key)
);

-- Notification preferences table
CREATE TABLE IF NOT EXISTS notification_preferences (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id VARCHAR(255) NOT NULL,
    user_type VARCHAR(20) DEFAULT 'student',
    attendance_alerts BOOLEAN DEFAULT true,
    exam_reminders BOOLEAN DEFAULT true,
    college_announcements BOOLEAN DEFAULT true,
    email_notifications BOOLEAN DEFAULT true,
    sms_notifications BOOLEAN DEFAULT false,
    push_notifications BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, user_type)
);

-- Insert some sample data for testing
INSERT INTO subjects (name, code, credits, semester) VALUES
('Data Structures & Algorithms', 'CS301', 4, 6),
('Database Management Systems', 'CS302', 4, 6),
('Computer Networks', 'CS303', 3, 6),
('Software Engineering', 'CS304', 3, 6),
('Operating Systems', 'CS305', 4, 6)
ON CONFLICT (code) DO NOTHING;

-- Insert sample exams
INSERT INTO exams (title, subject_id, exam_date, start_time, end_time, room_number) 
SELECT 
    'Mid-Term: ' || s.name,
    s.id,
    CURRENT_DATE + INTERVAL '7 days',
    '09:00:00',
    '12:00:00',
    'Room ' || (100 + ROW_NUMBER() OVER())
FROM subjects s
ON CONFLICT DO NOTHING;

-- Insert sample announcement categories
INSERT INTO announcement_categories (name, code, color, icon) VALUES
('Academics', 'academics', '#3B82F6', 'school'),
('Exams', 'exams', '#EF4444', 'quiz'),
('Events', 'events', '#10B981', 'event'),
('Administration', 'administration', '#6B7280', 'admin_panel_settings'),
('Scholarships', 'scholarships', '#F59E0B', 'school')
ON CONFLICT (code) DO NOTHING;

-- Insert sample announcements
INSERT INTO announcements (title, content, excerpt, category_id, priority) 
SELECT 
    'Mid-Term Examination Schedule Released',
    'The schedule for the upcoming mid-term examinations has been published. Please check your individual timetables and report any conflicts to the academic office within 48 hours.',
    'The schedule for the upcoming mid-term examinations has been published. Please check your individual timetables.',
    ac.id,
    'high'
FROM announcement_categories ac WHERE ac.code = 'exams'
UNION ALL
SELECT 
    'Library Hours Extended',
    'The library will be open 24/7 during the examination period starting next week. Additional study spaces and computer labs will also be available during extended hours.',
    'The library will be open 24/7 during the examination period starting next week.',
    ac.id,
    'normal'
FROM announcement_categories ac WHERE ac.code = 'academics'
UNION ALL
SELECT 
    'Tech Fest Registration Open',
    'Registration for the annual technology festival is now open. Early bird discounts available until next Friday. The festival will feature workshops, competitions, and networking opportunities.',
    'Registration for the annual technology festival is now open. Early bird discounts available until next Friday.',
    ac.id,
    'normal'
FROM announcement_categories ac WHERE ac.code = 'events';

-- Insert sample event categories
INSERT INTO event_categories (name, code, color, icon) VALUES
('Academic', 'academic', '#3B82F6', 'school'),
('Holidays', 'holidays', '#10B981', 'celebration'),
('Campus Events', 'campus', '#8B5CF6', 'event'),
('Workshops', 'workshops', '#F59E0B', 'build'),
('Sports', 'sports', '#EF4444', 'sports')
ON CONFLICT (code) DO NOTHING;

-- Insert sample calendar events
INSERT INTO calendar_events (title, description, start_date, start_time, end_time, location, is_public, category_id) 
SELECT 
    'Mid-Term Exams Begin',
    'Start of mid-term examination period',
    CURRENT_DATE + INTERVAL '7 days',
    '09:00:00',
    '17:00:00',
    'Various Rooms',
    true,
    ec.id
FROM event_categories ec WHERE ec.code = 'academic'
UNION ALL
SELECT 
    'Tech Workshop',
    'Annual technology workshop for students',
    CURRENT_DATE + INTERVAL '14 days',
    '10:00:00',
    '16:00:00',
    'Main Auditorium',
    true,
    ec.id
FROM event_categories ec WHERE ec.code = 'workshops'
UNION ALL
SELECT 
    'Holiday',
    'National Holiday - Campus Closed',
    CURRENT_DATE + INTERVAL '21 days',
    NULL,
    NULL,
    'Campus',
    true,
    ec.id
FROM event_categories ec WHERE ec.code = 'holidays';

-- Create views for easier data access
CREATE OR REPLACE VIEW upcoming_exams AS
SELECT 
    e.*,
    s.name as subject_name,
    s.code as subject_code
FROM exams e
LEFT JOIN subjects s ON e.subject_id = s.id
WHERE e.exam_date >= CURRENT_DATE
ORDER BY e.exam_date ASC;

-- Success message
SELECT 'Database setup completed successfully! You can now test your application.' as message;