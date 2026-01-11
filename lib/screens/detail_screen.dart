import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../db_helper.dart';
import '../models.dart';
import 'form_screen.dart';

// --- KONFIGURASI NOMOR HP BOS ---
const String nomorHpBos = "6281546246287"; // Ganti dengan nomor asli (Format 62...)

class DetailScreen extends StatefulWidget {
  final Sepatu sepatu;
  const DetailScreen({super.key, required this.sepatu});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  File? _imageFile;
  String _cleanDescription = "";
  String? _extractedSize;

  @override
  void initState() {
    super.initState();
    _processData();
  }

  // Fungsi memisahkan Foto & Ukuran dari teks Deskripsi
  void _processData() {
    String desc = widget.sepatu.deskripsi;
    
    // 1. Ambil Path Gambar
    RegExp imgExp = RegExp(r'\[Img: (.+)\]');
    Match? imgMatch = imgExp.firstMatch(desc);
    if (imgMatch != null) {
      String path = imgMatch.group(1)!;
      File imgFile = File(path);
      if (imgFile.existsSync()) {
        setState(() => _imageFile = imgFile);
      }
      desc = desc.replaceAll(imgMatch.group(0)!, '');
    }

    // 2. Ambil Ukuran
    RegExp sizeExp = RegExp(r'\[Size: (\d+)\]');
    Match? sizeMatch = sizeExp.firstMatch(desc);
    if (sizeMatch != null) {
      setState(() => _extractedSize = sizeMatch.group(1));
      desc = desc.replaceAll(sizeMatch.group(0)!, '');
    }

    setState(() {
      _cleanDescription = desc.trim();
    });
  }

  String _formatRupiah(int price) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(price);
  }

  // --- LOGIKA WHATSAPP ---
  Future<void> _laporKeBos() async {
    String text = "Lapor Pak, update stok barang:\n\n"
        "👟 *${widget.sepatu.merk} - ${widget.sepatu.model}*\n"
        "💰 Harga: ${_formatRupiah(widget.sepatu.harga)}\n"
        "📦 Sisa Stok: ${widget.sepatu.stok} pcs\n";
        
    if (_extractedSize != null) text += "📏 Ukuran: $_extractedSize\n";
    text += "\nMohon dicek. Terima kasih.";

    final urlString = "https://wa.me/$nomorHpBos?text=${Uri.encodeComponent(text)}";
    
    try {
      if (!await launchUrl(Uri.parse(urlString), mode: LaunchMode.externalApplication)) {
        throw 'Gagal membuka WhatsApp';
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // --- LOGIKA HAPUS DATA ---
  Future<void> _deleteSepatu() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Produk?"),
        content: const Text("Data yang dihapus tidak bisa dikembalikan."),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Batal", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: () async {
              await DatabaseHelper.instance.deleteSepatu(widget.sepatu.id!);
              if (mounted) {
                Navigator.pop(ctx); // Tutup dialog
                Navigator.pop(context); // Kembali ke Home
              }
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Cek apakah stok menipis (misal di bawah 5)
    bool isLowStock = widget.sepatu.stok < 5;

    return Scaffold(
      backgroundColor: Colors.grey[50], // Background agak abu sedikit biar elegan
      body: CustomScrollView(
        slivers: [
          // --- 1. HEADER FOTO BESAR (Parallax Effect) ---
          SliverAppBar(
            expandedHeight: 450, // Tinggi gambar 450px
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.5), shape: BoxShape.circle),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
               Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.5), shape: BoxShape.circle),
                child: IconButton(
                  icon: const Icon(Icons.edit, color: Colors.black),
                  onPressed: () async {
                    // Ke layar Edit
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => FormScreen(sepatu: widget.sepatu)));
                    if (mounted) Navigator.pop(context); // Refresh halaman dengan cara back
                  },
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _imageFile != null
                  ? Image.file(_imageFile!, fit: BoxFit.cover)
                  : Container(
                      color: Colors.grey[300],
                      child: const Center(child: Icon(Icons.image_not_supported, size: 80, color: Colors.grey)),
                    ),
            ),
          ),

          // --- 2. KONTEN DETAIL ---
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)), // Melengkung ke atas
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Garis kecil di tengah atas (Handle bar visual)
                  Center(
                    child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
                  ),
                  const SizedBox(height: 25),

                  // Merk & Nama Model
                  Text(widget.sepatu.merk.toUpperCase(), 
                    style: TextStyle(color: Colors.grey[500], fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 14)),
                  const SizedBox(height: 5),
                  Text(widget.sepatu.model, 
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, height: 1.1, color: Colors.black)),
                  
                  const SizedBox(height: 15),
                  
                  // Harga Besar
                  Text(_formatRupiah(widget.sepatu.harga), 
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500, color: Colors.black)),

                  const SizedBox(height: 30),

                  // --- KARTU STATISTIK (STOK & UKURAN) ---
                  Row(
                    children: [
                      // Kartu Stok
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            // Jika stok tipis warnanya merah muda, jika aman warnanya abu muda
                            color: isLowStock ? Colors.red[50] : Colors.grey[50],
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: isLowStock ? Colors.red.withOpacity(0.3) : Colors.transparent),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Sisa Stok", style: TextStyle(color: isLowStock ? Colors.red : Colors.grey[600], fontSize: 12)),
                              const SizedBox(height: 5),
                              Text("${widget.sepatu.stok} pcs", 
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isLowStock ? Colors.red : Colors.black)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      // Kartu Ukuran
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Ukuran", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                              const SizedBox(height: 5),
                              Text(_extractedSize ?? "-", 
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Deskripsi
                  const Text("Deskripsi Produk", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  Text(
                    _cleanDescription.isEmpty ? "Tidak ada deskripsi tambahan." : _cleanDescription,
                    style: TextStyle(color: Colors.grey[600], height: 1.6, fontSize: 15),
                  ),
                  
                  const SizedBox(height: 50), // Spasi bawah agar tidak mentok
                ],
              ),
            ),
          ),
        ],
      ),

      // --- TOMBOL AKSI BAWAH ---
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Tombol Hapus (Kecil Merah)
              InkWell(
                onTap: _deleteSepatu,
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                ),
              ),
              const SizedBox(width: 15),
              
              // Tombol Lapor Bos (Besar Hitam)
              Expanded(
                child: SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _laporKeBos,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat, size: 20),
                        SizedBox(width: 10),
                        Text("Laporan stok barang", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}