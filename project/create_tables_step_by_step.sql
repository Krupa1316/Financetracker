-- STEP-BY-STEP TABLE CREATION
-- Run each section separately in Supabase SQL Editor

-- ========================================
-- STEP 1: Enable UUID extension
-- ========================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ========================================
-- STEP 2: Create users table
-- ========================================
CREATE TABLE IF NOT EXISTS users (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  name text NOT NULL,
  email text UNIQUE NOT NULL,
  base_color text NOT NULL DEFAULT '#3B82F6',
  created_at timestamptz DEFAULT now()
);

-- Verify users table
SELECT 'users table created' as status;

-- ========================================
-- STEP 3: Create transactions table
-- ========================================
CREATE TABLE IF NOT EXISTS transactions (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid REFERENCES users(id) ON DELETE CASCADE,
  amount numeric NOT NULL,
  type text NOT NULL CHECK (type IN ('income', 'expense')),
  category text NOT NULL,
  note text DEFAULT '',
  date date DEFAULT CURRENT_DATE,
  created_at timestamptz DEFAULT now()
);

-- Verify transactions table
SELECT 'transactions table created' as status;

-- ========================================
-- STEP 4: Create groups table
-- ========================================
CREATE TABLE IF NOT EXISTS groups (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  name text NOT NULL,
  created_by uuid REFERENCES users(id) ON DELETE CASCADE,
  created_at timestamptz DEFAULT now()
);

-- Verify groups table
SELECT 'groups table created' as status;

-- ========================================
-- STEP 5: Create group_members table
-- ========================================
CREATE TABLE IF NOT EXISTS group_members (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  group_id uuid REFERENCES groups(id) ON DELETE CASCADE,
  user_id uuid REFERENCES users(id) ON DELETE CASCADE,
  joined_at timestamptz DEFAULT now(),
  UNIQUE(group_id, user_id)
);

-- Verify group_members table
SELECT 'group_members table created' as status;

-- ========================================
-- STEP 6: Create group_goals table
-- ========================================
CREATE TABLE IF NOT EXISTS group_goals (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  group_id uuid REFERENCES groups(id) ON DELETE CASCADE,
  user_id uuid REFERENCES users(id) ON DELETE CASCADE,
  title text NOT NULL,
  target_amount numeric DEFAULT 0,
  current_amount numeric DEFAULT 0,
  priority_level int DEFAULT 1 CHECK (priority_level IN (1, 2, 3)),
  created_at timestamptz DEFAULT now()
);

-- Verify group_goals table
SELECT 'group_goals table created' as status;

-- ========================================
-- STEP 7: Verify all tables exist
-- ========================================
SELECT 
  table_name,
  'EXISTS' as status
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_name IN ('users', 'transactions', 'groups', 'group_members', 'group_goals')
ORDER BY table_name;