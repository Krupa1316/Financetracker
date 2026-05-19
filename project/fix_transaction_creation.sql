-- Fix transaction creation UUID issue
-- Run this in Supabase SQL Editor

-- Make sure the transactions table has proper UUID generation
ALTER TABLE transactions ALTER COLUMN id SET DEFAULT uuid_generate_v4();

-- Also ensure the UUID extension is enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Test that the table can accept inserts without ID
-- This should work now:
-- INSERT INTO transactions (user_id, amount, type, category, note, date) 
-- VALUES ('some-user-id', 100.00, 'expense', 'Food', 'Test', CURRENT_DATE);

SELECT 'Transaction table UUID generation fixed!' as status;