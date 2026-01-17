import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'tambah_produk.dart';
import 'edit_produk.dart';
import 'detail.dart';
import '../../auth/profil.dart';
import '../../auth/auth_service.dart';
import '../../admin/struk/struk.dart'; 

class ListProdukPage extends StatefulWidget {
  const ListProdukPage({super.key});

  @override
  State<ListProdukPage> createState() => _ListProdukPageState();
}

class _ListProdukPageState extends State<ListProdukPage> {
  final _supabase = Supabase.instance.client;
  final AuthService _authService = AuthService();
  
  String? _userRole;
  bool _isLoading = true;
  String _selectedCategory = "All"; 

  @override
  void initState() {
    super.initState();
    _checkRole();
  }

  Future<void> _checkRole() async {
    final profile = await _authService.getCompleteProfile();
    if (mounted) {
      setState(() {
        _userRole = profile?['Role'];
        _isLoading = false;
      });
    }
  }

  // Fungsi pembantu untuk format mata uang 12.000
  String _formatHarga(dynamic harga) {
    if (harga == null) return "0";
    // Menghilangkan desimal ,0 dan menambah titik setiap 3 digit
    String stringHarga = harga.toString().split('.')[0];
    RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return stringHarga.replaceAllMapped(reg, (Match m) => '${m[1]}.');
  }

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = _userRole?.toLowerCase() == 'admin';

    return Scaffold(
      backgroundColor: const Color(0xFF141E30),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : Column(
              children: [
                const SizedBox(height: 50),
                _buildHeader(),
                const SizedBox(height: 25), 
                _buildSearchField(),
                const SizedBox(height: 20), 
                _buildCategoryFilter(), 
                const SizedBox(height: 10), 
                Expanded(
                  child: StreamBuilder<List<Map<String, dynamic>>>(
                    stream: _supabase
                        .from('produk')
                        .stream(primaryKey: ['ProdukID'])
                        .order('ProdukID', ascending: false),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator(color: Colors.amber));
                      }
                      if (snapshot.hasError) {
                        return const Center(child: Text("Gagal memuat data", style: TextStyle(color: Colors.white)));
                      }
                      
                      List<Map<String, dynamic>> listProduk = snapshot.data ?? [];
                      if (_selectedCategory != "All") {
                        listProduk = listProduk.where((item) {
                          return _getKategoriName(item['KategoriID']) == _selectedCategory;
                        }).toList();
                      }

                      return Stack(
                        children: [
                          GridView.builder(
                            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20), 
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.8,
                              crossAxisSpacing: 15,
                              mainAxisSpacing: 15,
                            ),
                            itemCount: listProduk.length,
                            itemBuilder: (context, index) => _buildProductCard(listProduk[index], isAdmin),
                          ),
                          if (isAdmin) _buildFloatingAddButton(),
                        ],
                      );
                    },
                  ),
                ),
                _buildBottomNavbar(isAdmin),
              ],
            ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> data, bool isAdmin) {
    final String rawUrl = data['Gambar']?.toString() ?? '';
    final String imageUrl = rawUrl.trim();

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailProdukPage(produk: data),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(25),
        ),
        // ClipRRect memastikan konten (gambar) tidak keluar dari Container yang melengkung
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: (imageUrl.isNotEmpty && imageUrl.toLowerCase().startsWith('http'))
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover, // Diubah ke cover agar memenuhi area atas card dengan rapi
                          width: double.infinity,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Center(
                                child: CircularProgressIndicator(color: Colors.amber, strokeWidth: 2));
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.broken_image, size: 50, color: Colors.grey);
                          },
                        )
                      : const Icon(Icons.fastfood, size: 50, color: Colors.grey),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Color(0xFFFBC013),
                  // Border radius bawah tetap mengikuti card
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(25),
                    bottomRight: Radius.circular(25),
                  ),
                ),
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['NamaProduk'] ?? 'Tanpa Nama',
                          style: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          _getKategoriName(data['KategoriID']),
                          style: const TextStyle(fontFamily: 'Inter', fontSize: 11, color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Rp. ${_formatHarga(data['Harga'])}", // Menggunakan fungsi format
                          style: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w900, fontSize: 16, color: Colors.black),
                        ),
                      ],
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Row(
                        children: [
                          if (isAdmin) ...[
                            _actionIcon(Icons.edit_outlined, Colors.black, () async {
                              await Navigator.push(context, MaterialPageRoute(builder: (context) => EditProdukPage(produk: data)));
                            }),
                            const SizedBox(width: 4), 
                            _actionIcon(Icons.delete, Colors.red, () => _showDeleteDialog(data['ProdukID'])),
                          ] else ...[
                            _actionIcon(Icons.add_shopping_cart, Colors.black, () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("${data['NamaProduk']} ditambah ke keranjang")),
                              );
                            }),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getKategoriName(dynamic id) {
    if (id == 2) return "Pizza";
    if (id == 3) return "Camilan";
    if (id == 4) return "Minuman";
    return "Burger";
  }

  Widget _buildCategoryFilter() {
    List<String> nav = ["All", "Burger", "Pizza", "Camilan", "Minuman"];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 20),
      child: Row(
        children: nav.map((e) => GestureDetector(
          onTap: () {
            setState(() {
              _selectedCategory = e; 
            });
          },
          child: Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10), 
            decoration: BoxDecoration(
              color: e == _selectedCategory ? const Color(0xFFFFC107) : const Color(0xFFFFFFFF), 
              borderRadius: BorderRadius.circular(20)
            ),
            child: Text(e, style: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.bold, color: Colors.black)),
          ),
        )).toList(),
      ),
    );
  }

  Widget _actionIcon(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4), 
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Icon(icon, color: color, size: 14), 
      ),
    );
  }

  Widget _buildFloatingAddButton() {
    return Positioned(
      bottom: 20,
      right: 15,
      child: GestureDetector(
        onTap: () async {
          await Navigator.push(
          context, 
          MaterialPageRoute(builder: (_) => const TambahProdukPage())
        );
      },
        child: Container(
          width: 60, 
          height: 60,
          decoration: const BoxDecoration(
            color: Colors.white, 
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
            ],
          ),
          child: const Icon(Icons.add, color: Color(0xFF14223D), size: 40),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Center(
        child: Text(
          "Daftar Produk", 
          style: TextStyle(fontFamily: 'Inter', color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)
        )
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              style: const TextStyle(color: Colors.black),
              decoration: InputDecoration(
                hintText: "Cari...",
                prefixIcon: const Icon(Icons.search, color: Colors.black),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12), 
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 15), 
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilPage())),
            child: Container(
              width: 48, 
              height: 48,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
              ),
              child: const Icon(Icons.person, color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavbar(bool isAdmin) {
    return Container(
      margin: const EdgeInsets.fromLTRB(15, 10, 15, 10),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFD9D9D9).withOpacity(0.9),
        borderRadius: BorderRadius.circular(35),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navbarItem(Icons.home, "Dashboard", false, () {}),
          _navbarItem(Icons.inventory_2, "Produk", true, () {}),
          _navbarItem(Icons.people, "Pelanggan", false, () {}),
          if (isAdmin) 
            _navbarItem(
              Icons.receipt, 
              "Struk", 
              false, 
              () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const StrukPage()));
              }
            ),
          _navbarItem(Icons.settings, "Pengaturan", false, () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilPage()));
          }),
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
          Icon(icon, color: Colors.black, size: 28),
          Text(label, style: const TextStyle(fontFamily: 'Inter', fontSize: 10, color: Colors.black, fontWeight: FontWeight.bold)),
          if (isActive)
            Container(
              margin: const EdgeInsets.only(top: 2),
              height: 2,
              width: 20,
              color: Colors.black,
            ),
        ],
      ),
    );
  }

  void _showDeleteDialog(int id) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        elevation: 20, 
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        content: Column(
          mainAxisSize: MainAxisSize.min, 
          children: [
            const Text(
              "Hapus?", 
              style: TextStyle(fontFamily: 'Inter', fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: 180, 
              child: const Text(
                "Apakah kamu yakin menghapus item tersebut?", 
                textAlign: TextAlign.center, 
                style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: Colors.grey, height: 1.4),
              ),
            ),
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _dialogButton("Tidak", const Color(0xFF14223D), () => Navigator.pop(context)),
                const SizedBox(width: 10),
                _dialogButton("Iya", const Color(0xFFFBC013), () async {
  try {
    // 1. Jalankan perintah hapus
    await _supabase.from('produk').delete().eq('ProdukID', id);

    if (mounted) {
      // 2. Tutup dialog
      Navigator.pop(context);

      // 3. Munculkan validasi SnackBar
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Produk berhasil dihapus"),
          backgroundColor: Color(0xFFFBC013), // Memberi warna hijau sebagai tanda sukses
          behavior: SnackBarBehavior.floating, // Membuat snackbar melayang (opsional)
          duration: Duration(seconds: 2),
        ),
      );
    }
  } catch (e) {
    if (mounted) {
      Navigator.pop(context);
      // Validasi jika gagal hapus
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal menghapus produk: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dialogButton(String text, Color color, VoidCallback onTap) {
    return Expanded(
      child: SizedBox(
        height: 38,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            elevation: 0,
          ),
          child: Text(
            text, 
            style: const TextStyle(fontFamily: 'Inter', color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)
          ),
        ),
      ),
    );
  }
}