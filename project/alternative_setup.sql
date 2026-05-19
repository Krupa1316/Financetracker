-- Alternative: Disable automatic user creation and handle it in the app
-- Run this if the trigger approach still doesn't work

-- Remove the problematic trigger
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS handle_new_user();

-- Update RLS policies to be more permissive for user creation
DROP POLICY IF EXISTS "Users can insert own data" ON users;
CREATE POLICY "Users can insert own data" ON users
  FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = id);

-- Also allow service role to insert (for the app to create profiles)
DROP POLICY IF EXISTS "Service role can insert users" ON users;
CREATE POLICY "Service role can insert users" ON users
  FOR INSERT TO service_role
  WITH CHECK (true);

SELECT 'Alternative setup complete - user profiles will be created by the app' as status;