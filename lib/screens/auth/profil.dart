import 'package:flutter/material.dart';
import 'auth_service.dart';
import '../admin/crud_produk/list_produk.dart';
import '..//admin/struk/struk.dart'; // Pastikan path import ini benar

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final AuthService _authService = AuthService();
  bool _isObscure = true;
  String? _userRole; // Tambahkan variabel role

  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _checkRole(); // Ambil role saat inisialisasi
  }

  // Fungsi untuk ambil role user
  Future<void> _checkRole() async {
    final profile = await _authService.getCompleteProfile();
    if (mounted) {
      setState(() {
        _userRole = profile?['Role'];
      });
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _getController(String key, String value) {
    if (!_controllers.containsKey(key)) {
      _controllers[key] = TextEditingController(text: value);
    } else {
      if (value.isNotEmpty && _controllers[key]!.text != value) {
        _controllers[key]!.text = value;
      }
    }
    return _controllers[key]!;
  }

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = _userRole?.toLowerCase() == 'admin'; // Cek admin

    return Scaffold(
      backgroundColor: const Color(0xFF141E30),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _authService.getCompleteProfile(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && _controllers.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          final userData = snapshot.data ?? {};

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 60),
                      _buildHeader(context),
                      const SizedBox(height: 20),
                      Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          image: const DecorationImage(
                            image: NetworkImage('https://cdn-icons-png.flaticon.com/512/6997/6997662.png'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      _buildProfileCard(userData, context),
                    ],
                  ),
                ),
              ),
              _buildBottomNavbar(isAdmin), // Masukkan status admin ke navbar
            ],
          );
        },
      ),
    );
  }

  // --- WIDGET PENUNJANG (Header, Card, dll tetap sama) ---
  
  Widget _buildProfileCard(Map<String, dynamic> data, BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 15),
      padding: const EdgeInsets.all(25),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 60,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 25),
          _fieldLabel("Nama"),
          _buildTextField("nama", data['NamaLengkap'] ?? "User"),
          _fieldLabel("Email"),
          _buildTextField("email", data['Email'] ?? "-"),
          _fieldLabel("Password"),
          _buildTextField("pass", "********", isPass: true),
          _fieldLabel("Sebagai"),
          _buildTextField("role", data['Role'] ?? "-"),
          const SizedBox(height: 20),
          Center(
            child: SizedBox(
              width: 140,
              height: 45,
              child: ElevatedButton(
                onPressed: () async {
                  await _authService.signOut();
                  if (mounted) {
                    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFC107),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  elevation: 5,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout, color: Colors.black, size: 20),
                    SizedBox(width: 8),
                    Text("LogOut", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 5, left: 2),
    child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black)),
  );

  Widget _buildTextField(String key, String value, {bool isPass = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        readOnly: true,
        obscureText: isPass ? _isObscure : false,
        controller: _getController(key, value),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          suffixIcon: isPass 
            ? IconButton(
                icon: Icon(
                  _isObscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, 
                  color: Colors.grey, 
                  size: 22
                ),
                onPressed: () => setState(() => _isObscure = !_isObscure),
              ) 
            : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_circle_left, color: Color(0xFFFFC107), size: 40),
          ),
          const Expanded(
            child: Center(
              child: Text("Pengaturan", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  // --- PERBAIKAN UTAMA DI NAVBAR ---

  Widget _buildBottomNavbar(bool isAdmin) {
    return Container(
      margin: const EdgeInsets.fromLTRB(15, 10, 15, 10),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFD9D9D9),
        borderRadius: BorderRadius.circular(35),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navbarItem(Icons.home, "Dashboard", false, () {}),
          _navbarItem(Icons.inventory_2, "Produk", false, () {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ListProdukPage()));
          }),
          _navbarItem(Icons.people, "Pelanggan", false, () {}),
          // Tombol Struk sekarang memiliki fungsi Navigasi
          if (isAdmin)
            _navbarItem(Icons.receipt, "Struk", false, () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const StrukPage()));
            }),
          _navbarItem(Icons.settings, "Pengaturan", true, () {}), 
        ],
      ),
    );
  }

  Widget _navbarItem(IconData icon, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.black, size: 26),
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.black, fontWeight: FontWeight.w500)),
          if (isActive)
            Container(height: 2, width: 20, color: Colors.black, margin: const EdgeInsets.only(top: 2)),
        ],
      ),
    );
  }
}