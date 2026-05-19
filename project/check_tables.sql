-- Check what tables currently exist in your database
SELECT 
  schemaname,
  tablename,
  tableowner
FROM pg_tables 
WHERE schemaname = 'public' 
ORDER BY tablename;

-- Also check if any of our expected tables exist
SELECT 
  table_name,
  CASE 
    WHEN table_name IN ('users', 'transactions', 'groups', 'group_members', 'group_goals') 
    THEN '✅ Expected table'
    ELSE '❓ Other table'
  END as status
FROM information_schema.tables 
WHERE table_schema = 'public'
ORDER BY table_name;