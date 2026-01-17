import 'package:flutter/material.dart';
import 'package:lat_ukk_adella/screens/splash/splash_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

// Import Pages
import 'screens/auth/auth_service.dart';
import 'screens/auth/login.dart';
import 'screens/auth/profil.dart';
import 'screens/admin/crud_produk/list_produk.dart';

// JALUR YANG BENAR (Harus melewati folder splash)
import 'screens/auth/splash/splash_screen.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await Supabase.initialize(
    url: 'https://bxgxxbfeuycbihvtrbbe.supabase.co',
    anonKey: 'sb_publishable_NLL0SqwUkLc13yC-llyOug_TQLLGB4d', 
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LuxeBun',
      initialRoute: '/splash', 
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/': (context) => const LoginScreenUI(),
        '/admin_produk': (context) => const ListProdukPage(),
        '/profil': (context) => const ProfilPage(),
      },
    );
  }
}