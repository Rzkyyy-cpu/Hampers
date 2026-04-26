import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../models/hamper.dart';
import '../theme.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final Hamper hamper;

  const ProductDetailScreen({super.key, required this.hamper});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final TextEditingController _greetingController = TextEditingController();

  void _launchWhatsApp(BuildContext context) async {
    final message = "Halo Hampers.ID, saya tertarik dengan produk *${widget.hamper.name}* seharga ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0).format(widget.hamper.price)}. Apakah stok masih ada?";
    final url = "https://wa.me/6281460912579?text=${Uri.encodeComponent(message)}";
    
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tidak dapat membuka WhatsApp")),
      );
    }
  }

  @override
  void dispose() {
    _greetingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 400,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'hamper-${widget.hamper.id}',
                child: widget.hamper.imageUrl != null && widget.hamper.imageUrl!.isNotEmpty
                    ? Image.network(widget.hamper.imageUrl!, fit: BoxFit.cover)
                    : Container(color: AppColors.emeraldPale, child: const Icon(Icons.featured_play_list, size: 100)),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.emeraldPale,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.hamper.category.toUpperCase(),
                          style: const TextStyle(color: AppColors.emeraldDark, fontWeight: FontWeight.bold, fontSize: 10),
                        ),
                      ),
                      if (widget.hamper.isFeatured)
                        const Text("✦ PILIHAN TERBAIK", style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 10)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.hamper.name,
                    style: GoogleFonts.cinzel(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.text),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currencyFormat.format(widget.hamper.price),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.gold),
                  ),
                  const SizedBox(height: 24),
                  const Text("Deskripsi Produk", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(
                    widget.hamper.description ?? "Tidak ada deskripsi untuk produk ini.",
                    style: const TextStyle(color: AppColors.textMuted, height: 1.6),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Icon(Icons.inventory_2_outlined, color: AppColors.emeraldDark, size: 20),
                      const SizedBox(width: 8),
                      Text("Stok tersedia: ${widget.hamper.stock} unit", style: const TextStyle(color: AppColors.textMuted)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text("Kartu Ucapan (Opsional)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _greetingController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Tulis ucapan untuk penerima di sini...",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.borderEmerald)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.emerald)),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, -5))],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  final auth = Provider.of<AuthProvider>(context, listen: false);
                  if (!auth.isAuthenticated) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Silakan login untuk menambah ke keranjang")),
                    );
                    Navigator.pushNamed(context, '/login');
                    return;
                  }
                  cart.addItem(widget.hamper, greeting: _greetingController.text);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text("Berhasil ditambah ke keranjang"),
                      backgroundColor: AppColors.emeraldDark,
                      behavior: SnackBarBehavior.floating,
                      action: SnackBarAction(label: "LIHAT", textColor: Colors.white, onPressed: () {
                        Navigator.pushNamed(context, '/cart');
                      }),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: AppColors.emeraldDark),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("KERANJANG", style: TextStyle(color: AppColors.emeraldDark, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () {
                  final auth = Provider.of<AuthProvider>(context, listen: false);
                  if (!auth.isAuthenticated) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Silakan login untuk bertanya via WhatsApp")),
                    );
                    Navigator.pushNamed(context, '/login');
                    return;
                  }
                  _launchWhatsApp(context);
                },
                icon: const FaIcon(FontAwesomeIcons.whatsapp),
                label: const Text("TANYA VIA WA"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
