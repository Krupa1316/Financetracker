import 'dart:io';

void main() async {
  print('🔍 Verifying Personal Finance Tracker Setup...\n');
  
  // Check if required files exist
  final requiredFiles = [
    '.env',
    'pubspec.yaml',
    'lib/main.dart',
    'secure_rls_policies.sql',
  ];
  
  bool allFilesExist = true;
  for (String file in requiredFiles) {
    if (File(file).existsSync()) {
      print('✅ $file exists');
    } else {
      print('❌ $file is missing');
      allFilesExist = false;
    }
  }
  
  if (!allFilesExist) {
    print('\n❌ Some required files are missing. Please check the setup.');
    return;
  }
  
  // Check .env content
  print('\n🔍 Checking environment configuration...');
  final envFile = File('.env');
  final envContent = await envFile.readAsString();
  
  if (envContent.contains('SUPABASE_URL=') && envContent.contains('SUPABASE_ANON_KEY=')) {
    print('✅ Environment variables are configured');
    
    if (envContent.contains('your_supabase_url_here') || envContent.contains('your_supabase_anon_key_here')) {
      print('⚠️  Warning: Default placeholder values detected in .env');
      print('   Please update with your actual Supabase credentials');
    } else {
      print('✅ Supabase credentials appear to be set');
    }
  } else {
    print('❌ Environment variables are not properly configured');
  }
  
  // Check pubspec.yaml dependencies
  print('\n🔍 Checking dependencies...');
  final pubspecFile = File('pubspec.yaml');
  final pubspecContent = await pubspecFile.readAsString();
  
  final requiredDeps = [
    'supabase_flutter',
    'flutter_dotenv',
    'provider',
    'intl',
    'fl_chart',
    'uuid',
  ];
  
  for (String dep in requiredDeps) {
    if (pubspecContent.contains(dep)) {
      print('✅ $dep dependency found');
    } else {
      print('❌ $dep dependency missing');
    }
  }
  
  print('\n📋 Setup Checklist:');
  print('□ 1. Run the three SQL scripts listed in SETUP_INSTRUCTIONS.md in Supabase SQL Editor');
  print('□ 2. Copy .env.example to .env and add your Supabase credentials');
  print('□ 3. Run: flutter pub get');
  print('□ 4. Run: dart run test_connection.dart');
  print('□ 5. Run: flutter run');
  
  print('\n🎯 Your Supabase project URL: https://supabase.com/dashboard/project/your_project_ref');
  print('\n✨ Setup verification complete!');
}