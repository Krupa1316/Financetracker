-- Complete fix for group creation - handles existing policies
-- Run this in Supabase SQL Editor

-- Drop ALL existing policies for groups table
DROP POLICY IF EXISTS "Group members can read groups" ON groups;
DROP POLICY IF EXISTS "Users can read groups they created" ON groups;
DROP POLICY IF EXISTS "Users can read groups they are members of" ON groups;
DROP POLICY IF EXISTS "Allow authenticated users to read groups" ON groups;
DROP POLICY IF EXISTS "Authenticated users can create groups" ON groups;

-- Drop ALL existing policies for group_members table
DROP POLICY IF EXISTS "Group members can read memberships" ON group_members;
DROP POLICY IF EXISTS "Users can read their own memberships" ON group_members;
DROP POLICY IF EXISTS "Group creators can read all memberships" ON group_members;
DROP POLICY IF EXISTS "Allow authenticated users to read group_members" ON group_members;
DROP POLICY IF EXISTS "Users can join groups" ON group_members;

-- Drop ALL existing policies for group_goals table
DROP POLICY IF EXISTS "Group members can manage goals" ON group_goals;
DROP POLICY IF EXISTS "Group members can read goals" ON group_goals;
DROP POLICY IF EXISTS "Group members can create goals" ON group_goals;
DROP POLICY IF EXISTS "Goal creators can update their goals" ON group_goals;
DROP POLICY IF EXISTS "Goal creators can delete their goals" ON group_goals;

-- Create new simple policies for groups
CREATE POLICY "groups_select_policy" ON groups
  FOR SELECT TO authenticated
  USING (true);

CREATE POLICY "groups_insert_policy" ON groups
  FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = created_by);

-- Create new simple policies for group_members
CREATE POLICY "group_members_select_policy" ON group_members
  FOR SELECT TO authenticated
  USING (true);

CREATE POLICY "group_members_insert_policy" ON group_members
  FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = user_id);

-- Create new simple policies for group_goals
CREATE POLICY "group_goals_all_policy" ON group_goals
  FOR ALL TO authenticated
  USING (true);

-- Verify policies were created
SELECT 
  schemaname,
  tablename,
  policyname,
  cmd
FROM pg_policies 
WHERE tablename IN ('groups', 'group_members', 'group_goals')
ORDER BY tablename, policyname;

SELECT 'All group policies recreated successfully!' as status;