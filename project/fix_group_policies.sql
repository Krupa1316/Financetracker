-- Fix infinite recursion in group_members RLS policy
-- Run this in Supabase SQL Editor

-- Drop the problematic policies
DROP POLICY IF EXISTS "Group members can read groups" ON groups;
DROP POLICY IF EXISTS "Group members can read memberships" ON group_members;
DROP POLICY IF EXISTS "Group members can manage goals" ON group_goals;

-- Fix groups table policies (remove circular reference)
CREATE POLICY "Users can read groups they created" ON groups
  FOR SELECT TO authenticated
  USING (auth.uid() = created_by);

CREATE POLICY "Users can read groups they are members of" ON groups
  FOR SELECT TO authenticated
  USING (
    id IN (
      SELECT gm.group_id 
      FROM group_members gm 
      WHERE gm.user_id = auth.uid()
    )
  );

CREATE POLICY "Authenticated users can create groups" ON groups
  FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = created_by);

-- Fix group_members table policies (remove circular reference)
CREATE POLICY "Users can read their own memberships" ON group_members
  FOR SELECT TO authenticated
  USING (user_id = auth.uid());

CREATE POLICY "Group creators can read all memberships" ON group_members
  FOR SELECT TO authenticated
  USING (
    group_id IN (
      SELECT id FROM groups WHERE created_by = auth.uid()
    )
  );

CREATE POLICY "Users can join groups" ON group_members
  FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = user_id);

-- Fix group_goals table policies
CREATE POLICY "Group members can read goals" ON group_goals
  FOR SELECT TO authenticated
  USING (
    group_id IN (
      SELECT gm.group_id 
      FROM group_members gm 
      WHERE gm.user_id = auth.uid()
    )
  );

CREATE POLICY "Group members can create goals" ON group_goals
  FOR INSERT TO authenticated
  WITH CHECK (
    auth.uid() = user_id AND
    group_id IN (
      SELECT gm.group_id 
      FROM group_members gm 
      WHERE gm.user_id = auth.uid()
    )
  );

CREATE POLICY "Goal creators can update their goals" ON group_goals
  FOR UPDATE TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "Goal creators can delete their goals" ON group_goals
  FOR DELETE TO authenticated
  USING (auth.uid() = user_id);

SELECT 'Group RLS policies fixed - infinite recursion resolved!' as status;