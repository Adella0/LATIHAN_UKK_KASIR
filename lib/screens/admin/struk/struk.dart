import 'package:flutter/material.dart';
import 'dart:typed_data'; // Untuk mengelola data gambar
import 'dart:ui' as ui; // Untuk proses render gambar
import 'package:flutter/rendering.dart'; // Untuk mendapatkan koordinat widget
import 'package:pdf/pdf.dart'; // Core library PDF
import 'package:pdf/widgets.dart' as pw; // Widget khusus PDF
import 'package:printing/printing.dart'; // Untuk memicu dialog simpan
import 'package:intl/intl.dart';

class StrukPage extends StatefulWidget {
  const StrukPage({super.key});

  @override
  State<StrukPage> createState() => _StrukPageState();
}

class _StrukPageState extends State<StrukPage> {
  // LANGKAH 3: Membuat GlobalKey untuk menangkap widget
  final GlobalKey _printKey = GlobalKey();

  // LANGKAH 4: Fungsi untuk mengonversi widget ke PDF
  Future<void> _generateAndDownloadPdf() async {
    try {
      // 1. Mencari object widget berdasarkan GlobalKey
      RenderRepaintBoundary? boundary = 
          _printKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      
      if (boundary == null) return;

      // 2. Mengonversi widget menjadi Image (Screenshot)
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      // 3. Membuat dokumen PDF
      final pdf = pw.Document();
      final imageWidget = pw.MemoryImage(pngBytes);

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.roll80, // Format kertas struk
          build: (pw.Context context) {
            return pw.Center(child: pw.Image(imageWidget));
          },
        ),
      );

      // 4. Membuka dialog sistem untuk simpan/download
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'Struk_LuxeBun_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
    } catch (e) {
      debugPrint("Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal mengunduh struk")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141E30),
      body: Column(
        children: [
          const SizedBox(height: 60),
          _buildHeader(context),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  // Memanggil widget struk yang sudah dibungkus RepaintBoundary
                  _buildStrukContent(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
          _buildDownloadButton(context),
          const SizedBox(height: 40),
        ],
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
            child: Text(
              "Struk",
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Inter', color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildStrukContent() {
    // LANGKAH 3: Membungkus Container putih dengan RepaintBoundary
    return RepaintBoundary(
      key: _printKey, // Menghubungkan ke GlobalKey
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'asset/images/logo_lux.png', 
              height: 60,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.fastfood, size: 50, color: Colors.orange),
            ),
            const SizedBox(height: 5),
            const Text("LuxeBun", style: TextStyle(fontFamily: 'Inter', fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
            const Text("Sumberpucung, Malang", style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: Colors.black54)),
            _dottedDivider(),
           // Kode sebelumnya:
// _rowItem("Tanggal", "12 Novem 2025"),

// Kode baru (otomatis):
// Pakai ini saja jika tidak mau setting di main.dart
_rowItem(
  "Tanggal", 
  DateFormat('dd MMM yyyy').format(DateTime.now()), 
),
            _rowItem("Kasir", "Reggita"),
            _dottedDivider(),
            _rowItem("Beef Burger  x1", "Rp38.000"),
            _rowItem("Mushroom Pizza  x1", "Rp50.000"),
            _rowItem("French Fries  x1", "Rp27.000"),
            _dottedDivider(),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Detail Transaksi", style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.bold, color: Colors.black)),
            ),
            const SizedBox(height: 10),
            _rowItem("Sub total", "Rp115.000"),
            _rowItem("Pajak", "Rp1.000"),
            _rowItem("Diskon", "Rp5.000"),
            _rowItem("Tunai", "Rp130.000"),
            _rowItem("Kembali", "Rp15.000"),
            _dottedDivider(),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Metode Pembayaran", style: TextStyle(fontFamily: 'Inter', color: Colors.black87)),
            ),
            _rowItem("Tunai", "Rp130.000"),
            _dottedDivider(),
            const SizedBox(height: 10),
            const Text("Terimakasih sudah order!", style: TextStyle(fontFamily: 'Inter', fontStyle: FontStyle.italic, fontSize: 12, color: Colors.black)),
          ],
        ),
      ),
    );
  }

  Widget _buildDownloadButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: GestureDetector(
        onTap: () => _showDownloadDialog(context),
        child: Container(
          width: double.infinity,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFFFFC107),
            borderRadius: BorderRadius.circular(25),
          ),
          child: const Center(
            child: Text("Download", style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black)),
          ),
        ),
      ),
    );
  }

  Widget _rowItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontFamily: 'Inter', fontSize: 13, color: Colors.black)),
          Text(value, style: const TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black)),
        ],
      ),
    );
  }

  Widget _dottedDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text("----------------------------------------------------------", maxLines: 1, style: TextStyle(color: Colors.grey.shade400, letterSpacing: 2)),
    );
  }

 void _showDownloadDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        // Mengecilkan padding internal agar kotak putih tidak terlalu besar
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min, // Mengikuti tinggi konten saja
          children: [
            const Text(
              "Download?", 
              style: TextStyle(fontFamily: 'Inter', fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)
            ),
            const SizedBox(height: 15),
            // Membungkus teks dalam SizedBox agar lebar terbatas dan menjadi 2 baris
            const SizedBox(
              width: 220, // Mengatur lebar agar teks otomatis wrap
              child: Text(
                "Apakah kamu yakin ingin download\nstruk dengan format PDF?", 
                textAlign: TextAlign.center, 
                style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: Colors.black54),
              ),
            ),
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.center, // Pusatkan tombol
              children: [
                _dialogButton("Tidak", const Color(0xFF14223D), () => Navigator.pop(context)),
                const SizedBox(width: 15), // Jarak antar tombol
                _dialogButton("Iya", const Color(0xFFFFC107), () {
                  Navigator.pop(context);
                  _generateAndDownloadPdf();
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dialogButton(String text, Color color, VoidCallback onTap) {
    return SizedBox(
      width: 90,
      height: 40,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(backgroundColor: color, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), elevation: 0),
        child: Text(text, style: const TextStyle(fontFamily: 'Inter', color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      ),
    );
  }
}