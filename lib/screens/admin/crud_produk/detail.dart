import 'package:flutter/material.dart';

class DetailProdukPage extends StatelessWidget {
  final Map<String, dynamic> produk;

  const DetailProdukPage({super.key, required this.produk});

  // Fungsi helper untuk format mata uang agar tidak ada ,0 dan ada titik ribuan
  String _formatHarga(dynamic harga) {
    if (harga == null) return "0";
    // Mengambil bagian angka depan saja (menghilangkan desimal)
    String stringHarga = harga.toString().split('.')[0];
    // Regex untuk menambahkan titik setiap 3 digit
    RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return stringHarga.replaceAllMapped(reg, (Match m) => '${m[1]}.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141E30), // Background gelap sesuai desain
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Area dengan Lingkaran Kuning Melengkung
            Stack(
              children: [
                // Background Kuning Melengkung
                Container(
                  height: 380,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFBC013),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(200),
                      bottomRight: Radius.circular(200),
                    ),
                  ),
                ),
                // Tombol Back
                Positioned(
                  top: 50,
                  left: 20,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back_ios_new, 
                        color: Colors.black, size: 20),
                    ),
                  ),
                ),
                // Judul "Detail Produk"
                const Positioned(
                  top: 55,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      "Detail Produk",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Inter',
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                // Gambar Produk Tengah
                Positioned(
                  bottom: 30,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: produk['Gambar'] != null && produk['Gambar'].toString().isNotEmpty
                        ? Image.network(
                            produk['Gambar'],
                            height: 220,
                            fit: BoxFit.contain,
                          )
                        : const Icon(Icons.fastfood, size: 150, color: Colors.black26),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Form Fields Area
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel("Nama"),
                  _buildTextField(produk['NamaProduk']?.toString() ?? ""),
                  
                  const SizedBox(height: 15),
                  _buildLabel("Kategori"),
                  _buildTextField(_getKategoriName(produk['KategoriID'])),
                  
                  const SizedBox(height: 15),
                  _buildLabel("Harga"),
                  // Menggunakan fungsi _formatHarga untuk menghilangkan ,0
                  _buildTextField("Rp${_formatHarga(produk['Harga'])}"),
                  
                  const SizedBox(height: 15),
                  _buildLabel("Stok"),
                  _buildTextField(produk['Stok']?.toString() ?? "0"),
                  
                  const SizedBox(height: 50), // Padding bawah
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget Label Teks Putih
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 5, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontFamily: 'Inter',
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // Widget Input Field (Read Only sesuai gambar desain)
  Widget _buildTextField(String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        value,
        style: const TextStyle(
          fontSize: 16,
          color: Colors.black87,
          fontFamily: 'Inter',
        ),
      ),
    );
  }

  // Fungsi helper untuk nama kategori
  String _getKategoriName(dynamic id) {
    if (id == 2) return "Pizza";
    if (id == 3) return "Camilan";
    if (id == 4) return "Minuman";
    return "Burger";
  }
}