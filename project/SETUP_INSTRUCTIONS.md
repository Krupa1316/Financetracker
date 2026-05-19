# 🚀 Personal Finance Tracker Setup Instructions

## 📋 Prerequisites
- Flutter SDK installed
- Supabase account created
- Android Studio or VS Code with Flutter extensions

## 🗄️ Database Setup

### Step 1: Access Your Supabase Project
1. Go to [supabase.com](https://supabase.com)
2. Sign in to your account
3. Open your project: `https://supabase.com/dashboard/project/fxlhcbslyvohatcanqlw`

### Step 2: Run Database Schema
1. In your Supabase dashboard, go to **SQL Editor**
2. Click **"New Query"**
3. Copy the entire content from `database_setup.sql` file
4. Paste it into the SQL editor
5. Click **"Run"** to execute the script

### Step 3: Verify Database Setup
After running the script, you should see:
- ✅ 5 tables created: `users`, `transactions`, `groups`, `group_members`, `group_goals`
- ✅ Row Level Security (RLS) enabled on all tables
- ✅ Proper indexes created for performance
- ✅ Automatic user profile creation trigger set up

## 🔑 Environment Configuration

Your `.env` file is already configured with:
```
SUPABASE_URL=https://fxlhcbslyvohatcanqlw.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZ4bGhjYnNseXZvaGF0Y2FucWx3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTc2NzI5OTUsImV4cCI6MjA3MzI0ODk5NX0.IlIx3JoyMWmSNyfoyCYxmKUdVdofJF7sOwv5Fvw7z9E
```

## 👤 Create Test User Account

### Option 1: Through the App (Recommended)
1. Run the Flutter app: `flutter run`
2. On the auth screen, click "Don't have an account? Sign Up"
3. Enter test credentials:
   - **Name**: Test User
   - **Email**: test@example.com
   - **Password**: test123456
4. Click "Sign Up"

### Option 2: Through Supabase Dashboard
1. Go to **Authentication** → **Users** in your Supabase dashboard
2. Click **"Add user"**
3. Enter:
   - **Email**: test@example.com
   - **Password**: test123456
   - **Email Confirm**: Yes
4. Click **"Create user"**

## 🧪 Add Sample Data (Optional)

After creating a test user, you can add sample transactions:

1. Go to **SQL Editor** in Supabase
2. First, get your user ID:
```sql
SELECT id, email FROM auth.users WHERE email = 'test@example.com';
```
3. Copy the user ID and run this query (replace `YOUR_USER_ID_HERE`):
```sql
INSERT INTO transactions (user_id, amount, type, category, note, date) VALUES
('YOUR_USER_ID_HERE', 5000.00, 'income', 'Salary', 'Monthly salary', CURRENT_DATE - INTERVAL '30 days'),
('YOUR_USER_ID_HERE', 1200.00, 'expense', 'Bills & Utilities', 'Rent payment', CURRENT_DATE - INTERVAL '29 days'),
('YOUR_USER_ID_HERE', 300.00, 'expense', 'Food & Dining', 'Groceries', CURRENT_DATE - INTERVAL '28 days'),
('YOUR_USER_ID_HERE', 150.00, 'expense', 'Transportation', 'Gas', CURRENT_DATE - INTERVAL '27 days'),
('YOUR_USER_ID_HERE', 2000.00, 'income', 'Business', 'Freelance work', CURRENT_DATE - INTERVAL '26 days'),
('YOUR_USER_ID_HERE', 80.00, 'expense', 'Entertainment', 'Movie tickets', CURRENT_DATE - INTERVAL '25 days'),
('YOUR_USER_ID_HERE', 250.00, 'expense', 'Shopping', 'Clothes', CURRENT_DATE - INTERVAL '24 days'),
('YOUR_USER_ID_HERE', 45.00, 'expense', 'Food & Dining', 'Restaurant', CURRENT_DATE - INTERVAL '23 days');
```

## 🚀 Running the App

1. **Install dependencies**:
   ```bash
   flutter pub get
   ```

2. **Run the app**:
   ```bash
   flutter run
   ```

3. **Build for release** (optional):
   ```bash
   flutter build apk --release
   ```

## 🔧 Troubleshooting

### Common Issues:

1. **"Table doesn't exist" error**:
   - Make sure you ran the complete `database_setup.sql` script
   - Check if RLS policies are enabled

2. **Authentication errors**:
   - Verify your Supabase URL and anon key in `.env`
   - Make sure the `.env` file is in the project root

3. **Build errors**:
   - Run `flutter clean` then `flutter pub get`
   - Make sure all dependencies are installed

### Verify Setup:
Run this test to verify everything is working:
```bash
dart run test_connection.dart
```

## 📱 App Features

Once set up, you can:
- ✅ Register/Login with email and password
- ✅ Add, edit, delete transactions
- ✅ View dashboard with balance and transaction history
- ✅ Create and join groups
- ✅ Set shared financial goals with priority levels
- ✅ Real-time updates for group activities
- ✅ Filter and sort transactions and goals

## 🎯 Next Steps

After setup is complete:
1. Test user registration and login
2. Add some transactions to see the dashboard
3. Create a group and add some goals
4. Invite other users to test group functionality

## 📞 Support

If you encounter any issues:
1. Check the console logs for error messages
2. Verify database tables exist in Supabase
3. Ensure RLS policies are properly configured
4. Test the Supabase connection using the test script