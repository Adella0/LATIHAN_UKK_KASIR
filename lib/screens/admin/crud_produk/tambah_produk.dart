import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data'; // Untuk handle data gambar (Web & Mobile)
import 'package:image_picker/image_picker.dart';

class TambahProdukPage extends StatefulWidget {
  const TambahProdukPage({super.key});

  @override
  State<TambahProdukPage> createState() => _TambahProdukPageState();
}

class _TambahProdukPageState extends State<TambahProdukPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  final _stokController = TextEditingController();
  
  Uint8List? _imageBytes; // Menampung data gambar agar muncul di kotak pratinjau
  String? _selectedKategori;
  final List<String> _kategoriList = ['Burger', 'Pizza', 'Camilan', 'Minuman'];
  bool _isLoading = false;

  // --- FUNGSI AMBIL GAMBAR ---
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80, // Kompres sedikit agar upload ringan
    );

    if (image != null) {
      final Uint8List bytes = await image.readAsBytes();
      setState(() {
        _imageBytes = bytes;
      });
    }
  }

  // --- FUNGSI SIMPAN & UPLOAD ---
  Future<void> _simpanProduk() async {
    // Validasi form (termasuk validasi angka di TextFormField)
    if (_formKey.currentState!.validate()) {
      
      // Safety Check: Memastikan parse angka tidak gagal sebelum dikirim ke database
      final hargaInput = double.tryParse(_hargaController.text);
      final stokInput = int.tryParse(_stokController.text);

      if (hargaInput == null || stokInput == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Harga atau Stok tidak valid!")),
        );
        return;
      }

      if (_imageBytes == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Silakan pilih foto produk terlebih dahulu")),
        );
        return;
      }

      setState(() => _isLoading = true);
      try {
        final supabase = Supabase.instance.client;

        // 1. Upload Gambar ke Storage
        final String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        await supabase.storage.from('foto_produk').uploadBinary(
          fileName, 
          _imageBytes!,
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );

        // 2. Ambil URL Publik gambar
        final String imageUrl = supabase.storage.from('foto_produk').getPublicUrl(fileName);

        // 3. Logika ID Kategori
        int kategoriId = 1; 
        if (_selectedKategori == 'Pizza') kategoriId = 2;
        if (_selectedKategori == 'Camilan') kategoriId = 3;
        if (_selectedKategori == 'Minuman') kategoriId = 4;

        // 4. Insert ke Database
        await supabase.from('produk').insert({
          'NamaProduk': _namaController.text,
          'Harga': hargaInput, // Menggunakan hasil parse
          'Stok': stokInput,   // Menggunakan hasil parse
          'KategoriID': kategoriId, 
          'Gambar': imageUrl, 
        });

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Produk Berhasil Ditambah"), backgroundColor:Color(0xFFFFC107)),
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141E30),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 60),
            _buildHeader(),
            const SizedBox(height: 20),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white, 
                borderRadius: BorderRadius.circular(30)
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
                    const SizedBox(height: 20),
                    
                    _buildImagePickerPlaceholder(),
                    
                    const SizedBox(height: 30),
                    _inputLabel("Nama"),
                    _buildTextField(_namaController, "Masukkan nama produk"),
                    
                    _inputLabel("Kategori"),
                    _buildDropdownField(),
                    
                    _inputLabel("Harga"),
                    _buildTextField(_hargaController, "Contoh: 38000", isNumber: true),
                    
                    _inputLabel("Stok"),
                    _buildTextField(_stokController, "Contoh: 10", isNumber: true),
                    
                    const SizedBox(height: 30),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _simpanProduk,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFC107),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        child: _isLoading 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                          : const Text("Tambah", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPER ---

  Widget _buildImagePickerPlaceholder() => Center(
    child: Column(
      children: [
        Container(
          height: 120, width: 150,
          decoration: BoxDecoration(
            color: Colors.grey[200], 
            borderRadius: BorderRadius.circular(15),
            image: _imageBytes != null 
              ? DecorationImage(image: MemoryImage(_imageBytes!), fit: BoxFit.cover)
              : null,
          ),
          child: _imageBytes == null 
            ? const Icon(Icons.image_outlined, size: 80, color: Colors.grey)
            : null,
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          onPressed: _pickImage,
          icon: const Icon(Icons.add, size: 18, color: Colors.black),
          label: Text(_imageBytes == null ? "Tambah Photo" : "Ganti Photo", style: const TextStyle(color: Colors.black, fontSize: 12)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFFC107), 
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
          ),
        )
      ],
    ),
  );  

  Widget _buildHeader() => Row(
    children: [
      const SizedBox(width: 20),
      GestureDetector(
        onTap: () => Navigator.pop(context),
        child: const CircleAvatar(backgroundColor: Color(0xFFFFC107), child: Icon(Icons.arrow_back, color: Colors.black)),
      ),
      const Expanded(child: Center(child: Text("Tambah Produk", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)))),
      const SizedBox(width: 60),
    ],
  );

  Widget _inputLabel(String label) => Padding(padding: const EdgeInsets.only(bottom: 8, top: 15), child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)));

  Widget _buildTextField(TextEditingController controller, String hint, {bool isNumber = false}) => TextFormField(
    controller: controller,
    keyboardType: isNumber ? TextInputType.number : TextInputType.text,
    style: const TextStyle(color: Colors.black), // Memastikan teks input terlihat
    decoration: InputDecoration(
      hintText: hint, 
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
    ),
    validator: (v) {
      if (v == null || v.isEmpty) return "Tidak boleh kosong";
      if (isNumber) {
        // Cek apakah input mengandung huruf atau karakter non-angka
        if (double.tryParse(v) == null) {
          return "Masukkan angka !";
        }
      }
      return null;
    },
  );

  Widget _buildDropdownField() => DropdownButtonFormField<String>(
    value: _selectedKategori,
    decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
    hint: const Text("Pilih kategori"),
    items: _kategoriList.map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
    onChanged: (val) => setState(() => _selectedKategori = val),
    validator: (v) => v == null ? "Pilih kategori" : null,
  );
}