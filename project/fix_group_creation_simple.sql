-- Simple fix for group creation - remove problematic RLS policies temporarily
-- Run this in Supabase SQL Editor

-- Temporarily disable RLS on group_members to allow group creation
ALTER TABLE group_members DISABLE ROW LEVEL SECURITY;

-- Or alternatively, create a more permissive policy
DROP POLICY IF EXISTS "Group members can read memberships" ON group_members;
DROP POLICY IF EXISTS "Users can read their own memberships" ON group_members;
DROP POLICY IF EXISTS "Group creators can read all memberships" ON group_members;

-- Simple policies that don't cause recursion
CREATE POLICY "Allow authenticated users to read group_members" ON group_members
  FOR SELECT TO authenticated
  USING (true);

CREATE POLICY "Users can join groups" ON group_members
  FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = user_id);

-- Fix groups table policy to be simpler
DROP POLICY IF EXISTS "Users can read groups they are members of" ON groups;
DROP POLICY IF EXISTS "Users can read groups they created" ON groups;

CREATE POLICY "Allow authenticated users to read groups" ON groups
  FOR SELECT TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can create groups" ON groups
  FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = created_by);

-- Re-enable RLS
ALTER TABLE group_members ENABLE ROW LEVEL SECURITY;

SELECT 'Simplified group policies applied - should fix recursion!' as status;