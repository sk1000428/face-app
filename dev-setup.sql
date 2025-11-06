-- Development Setup for FaceTrack Database
-- This script disables RLS for easier development

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Drop existing views first (if they exist)
DROP VIEW IF EXISTS student_attendance_summary CASCADE;
DROP VIEW IF EXISTS upcoming_exams CASCADE;

-- Drop existing tables in correct order (if they exist)
DROP TABLE IF EXISTS attendance_records CASCADE;
DROP TABLE IF EXISTS attendance_sessions CASCADE;
DROP TABLE IF EXISTS notification_preferences CASCADE;
DROP TABLE IF EXISTS user_settings CASCADE;
DROP TABLE IF EXISTS calendar_events CASCADE;
DROP TABLE IF EXISTS event_categories CASCADE;
DROP TABLE IF EXISTS announcements CASCADE;
DROP TABLE IF EXISTS announcement_categories CASCADE;
DROP TABLE IF EXISTS exams CASCADE;
DROP TABLE IF EXISTS classes CASCADE;
DROP TABLE IF EXISTS subjects CASCADE;
DROP TABLE IF EXISTS students CASCADE;

-- Students table (with all fields)
CREATE TABLE students (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    clerk_user_id VARCHAR(255) UNIQUE,
    student_id VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    profile_image_url TEXT,
    date_of_birth DATE,
    gender VARCHAR(10) CHECK (gender IN ('male', 'female', 'other')),
    address TEXT,
    emergency_contact_name VARCHAR(255),
    emergency_contact_phone VARCHAR(20),
    enrollment_date DATE DEFAULT CURRENT_DATE,
    graduation_date DATE,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'graduated', 'suspended')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Faculty table
CREATE TABLE faculty (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    clerk_user_id VARCHAR(255) UNIQUE,
    faculty_id VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    profile_image_url TEXT,
    department VARCHAR(100),
    designation VARCHAR(100),
    qualification VARCHAR(255),
    experience_years INTEGER,
    date_of_birth DATE,
    gender VARCHAR(10) CHECK (gender IN ('male', 'female', 'other')),
    address TEXT,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'retired')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- User roles table to track user types
CREATE TABLE user_roles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    clerk_user_id VARCHAR(255) UNIQUE NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('student', 'faculty', 'admin')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Subjects table
CREATE TABLE subjects (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    code VARCHAR(20) UNIQUE NOT NULL,
    credits INTEGER DEFAULT 3,
    semester INTEGER,
    description TEXT,
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Classes table
CREATE TABLE classes (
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

-- Exams table
CREATE TABLE exams (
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

-- Attendance sessions table
CREATE TABLE attendance_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    class_id UUID REFERENCES classes(id),
    session_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    status VARCHAR(20) DEFAULT 'scheduled',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Attendance records table
CREATE TABLE attendance_records (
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

-- Announcement categories table
CREATE TABLE announcement_categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    code VARCHAR(50) UNIQUE NOT NULL,
    color VARCHAR(7) DEFAULT '#3B82F6',
    icon VARCHAR(50),
    description TEXT,
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Announcements table
CREATE TABLE announcements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    excerpt TEXT,
    category_id UUID REFERENCES announcement_categories(id),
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

-- Event categories table
CREATE TABLE event_categories (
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
CREATE TABLE calendar_events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    category_id UUID REFERENCES event_categories(id),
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

-- User settings table
CREATE TABLE user_settings (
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
CREATE TABLE notification_preferences (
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

-- DISABLE ROW LEVEL SECURITY FOR DEVELOPMENT
ALTER TABLE students DISABLE ROW LEVEL SECURITY;
ALTER TABLE faculty DISABLE ROW LEVEL SECURITY;
ALTER TABLE user_roles DISABLE ROW LEVEL SECURITY;
ALTER TABLE subjects DISABLE ROW LEVEL SECURITY;
ALTER TABLE classes DISABLE ROW LEVEL SECURITY;
ALTER TABLE exams DISABLE ROW LEVEL SECURITY;
ALTER TABLE attendance_sessions DISABLE ROW LEVEL SECURITY;
ALTER TABLE attendance_records DISABLE ROW LEVEL SECURITY;
ALTER TABLE announcement_categories DISABLE ROW LEVEL SECURITY;
ALTER TABLE announcements DISABLE ROW LEVEL SECURITY;
ALTER TABLE event_categories DISABLE ROW LEVEL SECURITY;
ALTER TABLE calendar_events DISABLE ROW LEVEL SECURITY;
ALTER TABLE user_settings DISABLE ROW LEVEL SECURITY;
ALTER TABLE notification_preferences DISABLE ROW LEVEL SECURITY;

-- Create views
CREATE VIEW student_attendance_summary AS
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

CREATE VIEW upcoming_exams AS
SELECT 
    e.*,
    s.name as subject_name,
    s.code as subject_code
FROM exams e
LEFT JOIN subjects s ON e.subject_id = s.id
WHERE e.exam_date >= CURRENT_DATE
ORDER BY e.exam_date ASC;

-- Insert sample data
INSERT INTO subjects (name, code, credits, semester) VALUES
('Data Structures & Algorithms', 'CS301', 4, 6),
('Database Management Systems', 'CS302', 4, 6),
('Computer Networks', 'CS303', 3, 6),
('Software Engineering', 'CS304', 3, 6),
('Operating Systems', 'CS305', 4, 6);

INSERT INTO announcement_categories (name, code, color, icon) VALUES
('Academics', 'academics', '#3B82F6', 'school'),
('Exams', 'exams', '#EF4444', 'quiz'),
('Events', 'events', '#10B981', 'event'),
('Administration', 'administration', '#6B7280', 'admin_panel_settings'),
('Scholarships', 'scholarships', '#F59E0B', 'school');

INSERT INTO event_categories (name, code, color, icon) VALUES
('Academic', 'academic', '#3B82F6', 'school'),
('Holidays', 'holidays', '#10B981', 'celebration'),
('Campus Events', 'campus', '#8B5CF6', 'event'),
('Workshops', 'workshops', '#F59E0B', 'build'),
('Sports', 'sports', '#EF4444', 'sports');

-- Insert sample exams
INSERT INTO exams (title, subject_id, exam_date, start_time, end_time, room_number) 
SELECT 
    'Mid-Term: ' || s.name,
    s.id,
    CURRENT_DATE + INTERVAL '7 days',
    '09:00:00'::TIME,
    '12:00:00'::TIME,
    'Room ' || (100 + ROW_NUMBER() OVER())
FROM subjects s;

-- Insert sample announcements
INSERT INTO announcements (title, content, excerpt, category_id, priority) 
SELECT 
    'Mid-Term Examination Schedule Released',
    'The schedule for the upcoming mid-term examinations has been published. Please check your individual timetables and report any conflicts to the academic office within 48 hours.',
    'The schedule for the upcoming mid-term examinations has been published.',
    ac.id,
    'high'
FROM announcement_categories ac WHERE ac.code = 'exams'
UNION ALL
SELECT 
    'Library Hours Extended',
    'The library will be open 24/7 during the examination period starting next week. Additional study spaces and computer labs will also be available.',
    'The library will be open 24/7 during the examination period.',
    ac.id,
    'normal'
FROM announcement_categories ac WHERE ac.code = 'academics'
UNION ALL
SELECT 
    'Tech Fest Registration Open',
    'Registration for the annual technology festival is now open. Early bird discounts available until next Friday.',
    'Registration for the annual technology festival is now open.',
    ac.id,
    'normal'
FROM announcement_categories ac WHERE ac.code = 'events';

-- Insert sample calendar events
INSERT INTO calendar_events (title, description, start_date, start_time, end_time, location, is_public, category_id) 
SELECT 
    'Mid-Term Exams Begin',
    'Start of mid-term examination period',
    CURRENT_DATE + INTERVAL '7 days',
    '09:00:00'::TIME,
    '17:00:00'::TIME,
    'Various Rooms',
    true,
    ec.id
FROM event_categories ec WHERE ec.code = 'academic'
UNION ALL
SELECT 
    'Tech Workshop',
    'Annual technology workshop for students',
    CURRENT_DATE + INTERVAL '14 days',
    '10:00:00'::TIME,
    '16:00:00'::TIME,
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

-- Create storage bucket for profile images
INSERT INTO storage.buckets (id, name, public) 
VALUES ('profile-images', 'profile-images', true)
ON CONFLICT (id) DO NOTHING;

-- Success message
SELECT 'Development database setup completed successfully! 🎉 RLS is disabled for easier development.' as message;