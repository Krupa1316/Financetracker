-- Add sample transaction data to test the charts
-- Run this in Supabase SQL Editor after creating a user account

-- First, get your user ID (replace with your actual user email)
-- SELECT id FROM auth.users WHERE email = 'test@example.com';

-- Then replace 'YOUR_USER_ID_HERE' with the actual user ID and run:

/*
INSERT INTO transactions (user_id, amount, type, category, note, date) VALUES
-- Income transactions
('YOUR_USER_ID_HERE', 5000.00, 'income', 'Salary', 'Monthly salary', '2024-12-01'),
('YOUR_USER_ID_HERE', 2000.00, 'income', 'Business', 'Freelance work', '2024-11-15'),
('YOUR_USER_ID_HERE', 500.00, 'income', 'Investment', 'Dividend payment', '2024-10-20'),

-- Expense transactions for different categories
('YOUR_USER_ID_HERE', 1200.00, 'expense', 'Bills & Utilities', 'Rent payment', '2024-12-02'),
('YOUR_USER_ID_HERE', 300.00, 'expense', 'Food & Dining', 'Groceries', '2024-12-03'),
('YOUR_USER_ID_HERE', 150.00, 'expense', 'Transportation', 'Gas', '2024-12-04'),
('YOUR_USER_ID_HERE', 80.00, 'expense', 'Entertainment', 'Movie tickets', '2024-12-05'),
('YOUR_USER_ID_HERE', 250.00, 'expense', 'Shopping', 'Clothes', '2024-12-06'),
('YOUR_USER_ID_HERE', 45.00, 'expense', 'Food & Dining', 'Restaurant', '2024-12-07'),
('YOUR_USER_ID_HERE', 120.00, 'expense', 'Healthcare', 'Doctor visit', '2024-12-08'),
('YOUR_USER_ID_HERE', 200.00, 'expense', 'Bills & Utilities', 'Electricity', '2024-11-25'),
('YOUR_USER_ID_HERE', 180.00, 'expense', 'Food & Dining', 'Groceries', '2024-11-20'),
('YOUR_USER_ID_HERE', 90.00, 'expense', 'Transportation', 'Public transport', '2024-11-18'),
('YOUR_USER_ID_HERE', 350.00, 'expense', 'Shopping', 'Electronics', '2024-10-15'),
('YOUR_USER_ID_HERE', 75.00, 'expense', 'Entertainment', 'Concert tickets', '2024-10-10');
*/

-- Instructions:
-- 1. First run: SELECT id FROM auth.users WHERE email = 'your-email@example.com';
-- 2. Copy the user ID
-- 3. Replace 'YOUR_USER_ID_HERE' in the INSERT statement above
-- 4. Uncomment and run the INSERT statement

SELECT 'Sample data template ready! Follow the instructions above to add test data.' as status;