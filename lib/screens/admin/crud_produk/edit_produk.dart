import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

class EditProdukPage extends StatefulWidget {
  final Map<String, dynamic> produk;
  const EditProdukPage({super.key, required this.produk});

  @override
  State<EditProdukPage> createState() => _EditProdukPageState();
}

class _EditProdukPageState extends State<EditProdukPage> {
  final _supabase = Supabase.instance.client;

  late TextEditingController _namaController;
  late TextEditingController _hargaController;
  late TextEditingController _stokController;

  int? _selectedKategoriId;
  List<Map<String, dynamic>> _kategoriList = [];
  bool _isLoading = false;

  File? _imageFile;
  Uint8List? _webImage;
  final ImagePicker _picker = ImagePicker();
  String? _currentImageUrl;

 @override
void initState() {
  super.initState();
  _namaController = TextEditingController(text: widget.produk['NamaProduk']?.toString());
  
  // --- PERBAIKAN DI SINI ---
  // Ambil data harga, ubah ke double dulu agar aman, lalu bulatkan ke integer
  double hargaDouble = double.tryParse(widget.produk['Harga'].toString()) ?? 0;
  _hargaController = TextEditingController(text: hargaDouble.toInt().toString());
  // -------------------------

  _stokController = TextEditingController(text: widget.produk['Stok']?.toString());
  _currentImageUrl = widget.produk['Gambar']?.toString();

  if (widget.produk['KategoriID'] != null) {
    _selectedKategoriId = int.tryParse(widget.produk['KategoriID'].toString());
  }
  _fetchKategori();
}

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _webImage = bytes;
          if (!kIsWeb) {
            _imageFile = File(pickedFile.path);
          }
        });
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  Future<void> _fetchKategori() async {
    try {
      final data = await _supabase.from('kategori').select().order('id', ascending: true);
      if (mounted) {
        setState(() {
          _kategoriList = List<Map<String, dynamic>>.from(data);
        });
      }
    } catch (e) {
      debugPrint("Gagal memuat kategori: $e");
    }
  }

 Future<void> _updateProduk() async {
    // 1. Validasi Field Kosong
    if (_namaController.text.isEmpty || _hargaController.text.isEmpty || _stokController.text.isEmpty || _selectedKategoriId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua field wajib diisi!")),
      );
      return;
    }

    // 2. Validasi Angka untuk Harga dan Stok
    final int? hargaParsed = int.tryParse(_hargaController.text);
    final int? stokParsed = int.tryParse(_stokController.text);

    if (hargaParsed == null || stokParsed == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Harga dan Stok harus berupa angka !"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String finalImageUrl = _currentImageUrl ?? '';

      if (_webImage != null) {
        final fileName = 'img_${DateTime.now().millisecondsSinceEpoch}.jpg';
        await _supabase.storage.from('produk').uploadBinary(fileName, _webImage!);
        finalImageUrl = _supabase.storage.from('produk').getPublicUrl(fileName);
      }

      await _supabase.from('produk').update({
        'NamaProduk': _namaController.text,
        'Harga': hargaParsed, // Menggunakan hasil parse yang sudah divalidasi
        'Stok': stokParsed,   // Menggunakan hasil parse yang sudah divalidasi
        'KategoriID': _selectedKategoriId,
        'Gambar': finalImageUrl,
      }).eq('ProdukID', widget.produk['ProdukID']);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Produk Berhasil Diperbarui"), backgroundColor: const Color(0xFFFFC107)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141E30),
      body: Column( // Menggunakan Column agar Header tetap di atas
        children: [
          // HEADER TETAP (Fixed)
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              _buildHeaderBack(),
              // FOTO PRODUK (Sekarang nempel ke Header agar ikut logic Column)
              Positioned(
                bottom: -60, // Setengah lingkaran keluar dari header kuning
                child: _buildImageProfile(),
              ),
            ],
          ),
          
          const SizedBox(height: 70), // Memberi ruang untuk foto yang offset ke bawah

          // FORM INPUT (Scrollable)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel("Nama"),
                  _buildInputField(_namaController, "Nama Produk"),
                  _buildLabel("Kategori"),
                  _buildDropdownUI(),
                  _buildLabel("Harga"),
                  _buildInputField(_hargaController, "Harga", isNumber: true),
                  _buildLabel("Stok"),
                  _buildInputField(_stokController, "Stok", isNumber: true),
                  const SizedBox(height: 40),
                  _buildButtonSimpan(),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageProfile() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          width: 130,
          height: 130,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
            color: Colors.white,
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
          ),
          child: ClipOval(
            child: _buildImageWidget(),
          ),
        ),
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFFFBC013), // Warna kuning agar senada
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
            ),
            child: const Icon(Icons.edit, color: Colors.black, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildImageWidget() {
    if (_webImage != null) {
      return Image.memory(_webImage!, fit: BoxFit.cover);
    } else if (_currentImageUrl != null && _currentImageUrl!.isNotEmpty) {
      return Image.network(
        _currentImageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.fastfood, size: 50, color: Colors.grey),
      );
    }
    return const Icon(Icons.fastfood, size: 50, color: Colors.grey);
  }

  Widget _buildHeaderBack() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFFBC013),
        borderRadius: BorderRadius.vertical(bottom: Radius.elliptical(250, 80)),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 50,
            left: 10,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const Positioned(
            top: 55,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                "Edit Produk",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownUI() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: _selectedKategoriId,
          isExpanded: true,
          dropdownColor: Colors.white,
          items: _kategoriList.map((kat) {
            return DropdownMenuItem<int>(
              value: int.tryParse(kat['id'].toString()),
              child: Text(kat['NamaKategori'] ?? '', style: const TextStyle(color: Colors.black)),
            );
          }).toList(),
          onChanged: (val) => setState(() => _selectedKategoriId = val),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(top: 15, bottom: 5),
    child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
  );

  Widget _buildInputField(TextEditingController controller, String hint, {bool isNumber = false}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.black),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          border: InputBorder.none,
          hintText: hint,
        ),
      ),
    );
  }

  Widget _buildButtonSimpan() {
    return Center(
      child: SizedBox(
        width: double.infinity, // Buat tombol lebar agar mudah ditekan
        height: 50,
        child: ElevatedButton(
          onPressed: _isLoading ? null : _updateProduk,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFBC013),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: _isLoading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
              : const Text("Simpan Perubahan", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
    );
  }
}