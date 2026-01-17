import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // --- LOGIN ---
  Future<AuthResponse> signIn(String email, String password) async {
    try {
      return await _supabase.auth.signInWithPassword(
        email: email, 
        password: password
      );
    } on AuthException catch (e) {
      throw e.message; 
    } catch (e) {
      throw "Terjadi kesalahan koneksi.";
    }
  }

  // --- CEK KEBERADAAN EMAIL --- 
// Di dalam class AuthService
Future<bool> checkPasswordOnly(String password) async {
  try {
    final response = await _supabase
        .from('users')
        .select('Password') 
        .eq('Password', password)
        .limit(1);
    
    // Jika data tidak kosong, berarti password tersebut terdaftar di database
    return (response as List).isNotEmpty;
  } catch (e) {
    print("Error cek password: $e");
    return false;
  }
}
Future<bool> checkEmailExists(String email) async {
  final response = await _supabase
      .from('users')
      .select('Email') // Pastikan 'Email' sama dengan di database
      .ilike('Email', email)
      .maybeSingle();
  return response != null;
}

  // --- AMBIL ROLE ---
  Future<String?> getUserRole(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select('Role')
          .eq('id', userId)
          .maybeSingle();
      return response?['Role'] as String?;
    } catch (e) { 
      return null; 
    }
  }

  // --- AMBIL PROFIL LENGKAP ---
  Future<Map<String, dynamic>?> getCompleteProfile() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final response = await _supabase
          .from('users')
          .select('*')
          .eq('id', user.id)
          .maybeSingle();

      return response; 
    } catch (e) { 
      return null; 
    }
  }

  // --- LOGOUT ---
  Future<void> signOut() async => await _supabase.auth.signOut();
}