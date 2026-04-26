import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../theme.dart';
import '../providers/auth_provider.dart';
import '../providers/hamper_provider.dart';
import '../models/hamper.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  void _showHamperForm(BuildContext context, {Hamper? hamper}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => HamperForm(hamper: hamper),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<HamperProvider>();

    if (!auth.isAdmin) {
      return const Scaffold(body: Center(child: Text('Akses Ditolak')));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('ADMIN DASHBOARD', style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, letterSpacing: 1)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.text,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.fetchHampers(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: _statCard('Total Produk', provider.hampers.length.toString())),
                  const SizedBox(width: 12),
                  Expanded(child: _statCard('Stok Tipis', provider.hampers.where((h) => h.stock < 10).length.toString(), color: Colors.red)),
                ],
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('DAFTAR HAMPERS', style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, fontSize: 16)),
                  ElevatedButton.icon(
                    onPressed: () => _showHamperForm(context),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('TAMBAH'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldDark, foregroundColor: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildProductList(provider, auth.token ?? ''),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, {Color color = AppColors.text}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderEmerald),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(label.toUpperCase(), style: const TextStyle(fontSize: 8, color: AppColors.textMuted, fontWeight: FontWeight.bold)),
          Text(value, style: GoogleFonts.cinzel(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildProductList(HamperProvider provider, String token) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.hampers.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final h = provider.hampers[index];
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.borderEmerald)),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: h.imageUrl != null && h.imageUrl!.startsWith('http')
                ? Image.network(h.imageUrl!, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_,__,___)=>const Icon(Icons.gif_box))
                : Image.file(File(h.imageUrl ?? ''), width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_,__,___)=>const Icon(Icons.gif_box)),
            ),
            title: Text(h.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text(h.category, style: const TextStyle(fontSize: 12)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(icon: const Icon(Icons.edit, color: AppColors.emeraldDark, size: 20), onPressed: () => _showHamperForm(context, hamper: h)),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Hapus?'),
                        content: Text('Hapus "${h.name}"?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus', style: TextStyle(color: Colors.red))),
                        ],
                      ),
                    );
                    if (confirm == true) provider.deleteHamper(h.id!, token);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class HamperForm extends StatefulWidget {
  final Hamper? hamper;
  const HamperForm({super.key, this.hamper});

  @override
  State<HamperForm> createState() => _HamperFormState();
}

class _HamperFormState extends State<HamperForm> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _descController = TextEditingController();
  final _imageController = TextEditingController();
  String _category = 'Umum';
  bool _isFeatured = false;
  File? _pickedImage;

  @override
  void initState() {
    super.initState();
    if (widget.hamper != null) {
      final h = widget.hamper!;
      _nameController.text = h.name;
      _priceController.text = h.price.toString();
      _stockController.text = h.stock.toString();
      _descController.text = h.description ?? '';
      _imageController.text = h.imageUrl ?? '';
      _category = h.category;
      _isFeatured = h.isFeatured;
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _pickedImage = File(pickedFile.path);
        _imageController.text = pickedFile.path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.hamper == null ? 'TAMBAH HAMPERS' : 'EDIT HAMPERS', style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, color: AppColors.gold, fontSize: 18)),
            const SizedBox(height: 24),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'NAMA HAMPERS')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextField(controller: _priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'HARGA (RP)'))),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: _stockController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'STOK'))),
              ],
            ),
            const SizedBox(height: 12),
            TextField(controller: _descController, maxLines: 2, decoration: const InputDecoration(labelText: 'DESKRIPSI')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextField(controller: _imageController, decoration: const InputDecoration(labelText: 'URL ATAU PATH GAMBAR'))),
                IconButton(onPressed: _pickImage, icon: const Icon(Icons.photo_library, color: AppColors.emeraldDark)),
              ],
            ),
            if (_pickedImage != null) Padding(padding: const EdgeInsets.all(8), child: Image.file(_pickedImage!, height: 80)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _category,
              items: ['Umum', 'Makanan', 'Ibadah', 'Minuman', 'Pecah Belah', 'Pakaian'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _category = val!),
              decoration: const InputDecoration(labelText: 'KATEGORI'),
            ),
            CheckboxListTile(
              title: const Text('Produk Unggulan', style: TextStyle(fontSize: 14)),
              value: _isFeatured,
              onChanged: (val) => setState(() => _isFeatured = val!),
              activeColor: AppColors.emerald,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final h = Hamper(
                    id: widget.hamper?.id,
                    name: _nameController.text,
                    price: double.tryParse(_priceController.text) ?? 0,
                    stock: int.tryParse(_stockController.text) ?? 0,
                    description: _descController.text,
                    imageUrl: _imageController.text,
                    category: _category,
                    isFeatured: _isFeatured,
                  );
                  final auth = context.read<AuthProvider>();
                  final provider = context.read<HamperProvider>();
                  
                  final result = widget.hamper == null 
                    ? await provider.addHamper(h, auth.token!)
                    : await provider.updateHamper(h.id!, h, auth.token!);

                  if (result['success']) {
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'])));
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldDark, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
                child: const Text('SIMPAN PERUBAHAN'),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
