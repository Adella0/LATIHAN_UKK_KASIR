import 'package:flutter/material.dart';
import 'auth_service.dart';

class LoginScreenUI extends StatefulWidget {
  const LoginScreenUI({super.key});

  @override
  State<LoginScreenUI> createState() => _LoginScreenUIState();
}

class _LoginScreenUIState extends State<LoginScreenUI> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  bool _obscurePassword = true;

  String? _emailError;
  String? _passwordError;

 Future<void> _signIn() async {
  // Reset error setiap kali tombol ditekan
  setState(() {
    _emailError = null;
    _passwordError = null;
  });

  final email = _emailController.text.trim();
  final password = _passwordController.text.trim();

  // 1. Validasi Input Kosong (Lokal)
  if (email.isEmpty || password.isEmpty) {
    setState(() {
      if (email.isEmpty) _emailError = "Email jangan dikosongkan ya!";
      if (password.isEmpty) _passwordError = "Passwordnya jangan dikosongkan ya!";
    });
    return;
  }

  setState(() => _isLoading = true);

  try {
    // 2. CEK DATABASE: Apakah data ada di tabel 'users'?
    final bool emailAda = await _authService.checkEmailExists(email);
    final bool passwordAda = await _authService.checkPasswordOnly(password);

    // 3. CEK AUTH: Login resmi ke Supabase Auth
    bool loginBerhasil = false;
    try {
      final response = await _authService.signIn(email, password);
      if (response.user != null) loginBerhasil = true;
    } catch (e) {
      loginBerhasil = false;
    }

    setState(() => _isLoading = false);

    // --- LOGIKA VALIDASI 3 KONDISI PADA FIELD ---
    setState(() {
      if (!emailAda && !passwordAda) {
        // Kondisi 1: Keduanya salah
        _emailError = "email salah!";
        _passwordError = "password salah!";
      } 
      else if (!emailAda && passwordAda) {
        // Kondisi 2: Hanya email salah
        _emailError = "email salah!";
      } 
      else if (emailAda && !loginBerhasil) {
        // Kondisi 3: Email benar, tapi password untuk email tersebut salah
        _passwordError = "password salah!";
      } 
      else if (loginBerhasil) {
        // Jika berhasil, pindah halaman
        Navigator.pushReplacementNamed(context, '/admin_produk');
      }
    });

  } catch (e) {
    setState(() => _isLoading = false);
    _showSnackBarError("Gagal memvalidasi data");
  }
}

// Fungsi pembantu untuk memunculkan pesan merah di bagian bawah
void _showSnackBarError(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, 
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center
      ),
      backgroundColor: Colors.redAccent,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      duration: const Duration(seconds: 3),
    ),
  );
}

 @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Scaffold tetap biru untuk area Header atas
      backgroundColor: const Color(0xFF0D1B3E), 
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // HEADER (Tetap sama)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 40, bottom: 30),
                child: Column(
                  children: [
                    const Text("Login", style: TextStyle(color: Colors.white70, fontSize: 16)),
                    const SizedBox(height: 10),
                    const Text(
                      "Selamat datang!",
                      style: TextStyle(color: Color(0xFFFFC107), fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Silakan masuk dengan akun Anda\nuntuk melanjutkan",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    const SizedBox(height: 25),
                    Image.asset(
                      'asset/images/logo_lux.png',
                      height: 100,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.fastfood, size: 80, color: Colors.orange),
                    ),
                  ],
                ),
              ),

              // FORM: Menggunakan Container yang dipaksa minimal seukuran sisa layar
              Container(
                width: double.infinity,
                // PENTING: Menggunakan MediaQuery agar tinggi minimal container putih 
                // mencapai bagian paling bawah layar
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height - 300, 
                ),
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Login",
                      style: TextStyle(color: Colors.black, fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 30),

                    // EMAIL
                    const Text("Email", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        hintText: "Email",
                        errorText: _emailError, // Menampilkan error di bawah field
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onChanged: (_) => setState(() => _emailError = null),
                    ),
                    const SizedBox(height: 20),

                    // PASSWORD
                    const Text("Password", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        hintText: "Password",
                        errorText: _passwordError, // Menampilkan error di bawah field
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onChanged: (_) => setState(() => _passwordError = null),
                    ),
                    const SizedBox(height: 40),

                    // BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _signIn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFC107),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          elevation: 4,
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.black)
                            : const Text("Login", style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    // Memberikan sedikit space di bawah agar tidak terlalu mepet dasar layar
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}