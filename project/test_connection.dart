import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  print('🔄 Testing Supabase connection...\n');
  
  try {
    // Load environment variables
    await dotenv.load(fileName: ".env");
    print('✅ Environment loaded successfully');
    print('   URL: ${dotenv.env['SUPABASE_URL']}');
    print('   Key: ${dotenv.env['SUPABASE_ANON_KEY']?.substring(0, 20)}...\n');
    
    // Initialize Supabase
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );
    print('✅ Supabase initialized successfully\n');
    
    final client = Supabase.instance.client;
    
    // Test each table
    final tables = ['users', 'transactions', 'groups', 'group_members', 'group_goals'];
    
    for (String table in tables) {
      try {
        await client.from(table).select('*').limit(1);
        print('✅ Table "$table" is accessible');
      } catch (e) {
        print('❌ Table "$table" error: $e');
      }
    }
    
    print('\n🎉 Database setup verification complete!');
    print('\n📝 Next steps:');
    print('1. Run: flutter run');
    print('2. Create a test user account');
    print('3. Start using the app!');
    
  } catch (e) {
    print('❌ Setup verification failed: $e');
    print('\n🔧 Troubleshooting:');
    print('1. Check if .env file exists and has correct values');
    print('2. Verify Supabase project is active');
    print('3. Run the three SQL scripts listed in SETUP_INSTRUCTIONS.md in Supabase SQL Editor');
  }
}