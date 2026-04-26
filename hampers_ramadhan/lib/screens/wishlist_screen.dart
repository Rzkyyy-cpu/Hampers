import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/wishlist_provider.dart';
import '../theme.dart';
import 'product_detail_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlist = context.watch<WishlistProvider>();
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: Text("Produk Favorit", style: GoogleFonts.cinzel(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.text,
        elevation: 0,
      ),
      body: wishlist.wishlist.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.favorite_border, size: 80, color: AppColors.emeraldPale),
                  const SizedBox(height: 16),
                  const Text("Belum ada produk favorit"),
                ],
              ),
            )
          : ListView.builder(
              itemCount: wishlist.wishlist.length,
              itemBuilder: (context, index) {
                final hamper = wishlist.wishlist[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(hamper: hamper))),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(hamper.imageUrl ?? '', width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.gif_box)),
                    ),
                    title: Text(hamper.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(currencyFormat.format(hamper.price)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => wishlist.toggleFavorite(hamper),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
