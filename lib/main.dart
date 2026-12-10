import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Muat SUPABASE_URL dan SUPABASE_ANON_KEY dari file .env
  await dotenv.load(fileName: '.env');

  final url = dotenv.env['SUPABASE_URL']?.trim() ?? '';
  final anonKey = dotenv.env['SUPABASE_ANON_KEY']?.trim() ?? '';

  if (url.isEmpty || anonKey.isEmpty) {
    runApp(const _EnvMissingApp());
    return;
  }

  await Supabase.initialize(url: url, anonKey: anonKey);

  runApp(const KittyWatchlistApp());
}

class KittyWatchlistApp extends StatelessWidget {
  const KittyWatchlistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Kitty Watchlist',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialBinding: InitialBinding(),
      initialRoute: AppPages.initial,
      getPages: AppPages.pages,
    );
  }
}

/// Tampilan pengingat bila file .env belum diisi.
class _EnvMissingApp extends StatelessWidget {
  const _EnvMissingApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Konfigurasi .env belum diisi.\n'
              'Salin .env.example menjadi .env lalu isi '
              'SUPABASE_URL dan SUPABASE_ANON_KEY.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
