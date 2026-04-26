import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:badges/badges.dart' as badges;
import '../theme.dart';
import '../providers/auth_provider.dart';
import '../providers/hamper_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/wishlist_provider.dart';
import '../models/hamper.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'wishlist_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<HamperProvider>().fetchCategories();
      context.read<HamperProvider>().fetchHampers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final hamperProvider = context.watch<HamperProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(context, auth),
      body: RefreshIndicator(
        onRefresh: () async {
          await hamperProvider.fetchCategories();
          await hamperProvider.fetchHampers();
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHero(),
              _buildFilters(hamperProvider),
              _buildProductGrid(hamperProvider),
              const SizedBox(height: 40),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, AuthProvider auth) {
    return AppBar(
      title: Row(
        children: [
          const Text('☽', style: TextStyle(color: AppColors.gold, fontSize: 24)),
          const SizedBox(width: 8),
          Text(
            'HAMPERS',
            style: GoogleFonts.cinzel(
              color: AppColors.gold,
              fontWeight: FontWeight.bold,
              fontSize: 18,
              letterSpacing: 2,
            ),
          ),
          Text(
            '.ID',
            style: GoogleFonts.cinzel(
              color: AppColors.emeraldDark,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WishlistScreen())),
          icon: const Icon(Icons.favorite_border, color: AppColors.emeraldDark),
        ),
        Consumer<CartProvider>(
          builder: (context, cart, child) => badges.Badge(
            position: badges.BadgePosition.topEnd(top: 5, end: 5),
            showBadge: cart.itemCount > 0,
            badgeContent: Text(cart.itemCount.toString(), style: const TextStyle(color: Colors.white, fontSize: 10)),
            badgeStyle: const badges.BadgeStyle(badgeColor: AppColors.gold),
            child: IconButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
              icon: const Icon(Icons.shopping_cart_outlined, color: AppColors.emeraldDark),
            ),
          ),
        ),
        if (auth.isAuthenticated) ...[
          if (auth.isAdmin)
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/dashboard'),
              child: const Text('Admin', style: TextStyle(color: AppColors.emeraldDark)),
            ),
          IconButton(
            onPressed: () => auth.logout(),
            icon: const Icon(Icons.logout, color: AppColors.textMuted),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: TextButton(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              child: const Text('MASUK', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
            ),
          ),
      ],
    );
  }

  Widget _buildHero() {
    return StreamBuilder(
      stream: Stream.periodic(const Duration(seconds: 1)),
      builder: (context, snapshot) {
        final now = DateTime.now();
        final eid = DateTime(2026, 3, 20); 
        final diff = eid.difference(now);
        
        final days = diff.inDays;
        final hours = diff.inHours % 24;
        final minutes = diff.inMinutes % 60;
        final seconds = diff.inSeconds % 60;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.emeraldPale, AppColors.goldPale],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.timer_outlined, size: 16, color: AppColors.gold),
                    const SizedBox(width: 8),
                    Text(
                      '$days HARI $hours:$minutes:$seconds MENUJU IDUL FITRI',
                      style: GoogleFonts.cinzel(
                        color: AppColors.gold,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: GoogleFonts.cinzel(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                  children: [
                    const TextSpan(text: 'Hampers\n'),
                    TextSpan(
                      text: 'Penuh Berkah',
                      style: const TextStyle(color: AppColors.emeraldDark),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Koleksi hampers premium yang menghadirkan kehangatan dan kebahagiaan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilters(HamperProvider provider) {
    final displayCategories = ['', ...provider.categories];
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 800),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (val) => provider.fetchHampers(search: val),
              decoration: InputDecoration(
                hintText: 'Cari hampers...',
                prefixIcon: const Icon(Icons.search),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: displayCategories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = displayCategories[index];
                  final isSelected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat.isEmpty ? 'Semua' : cat),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedCategory = cat);
                      provider.fetchHampers(category: cat);
                    },
                    selectedColor: AppColors.emeraldPale,
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.emeraldDark : AppColors.textMuted,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductGrid(HamperProvider provider) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    // Logic: 8 columns if web/large screen (> 1400px), 
    // but using MaxCrossAxisExtent for smoother resizing
    final double maxExtent = screenWidth > 1200 ? screenWidth / 8.2 : 200;

    if (provider.isLoading) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: maxExtent,
          childAspectRatio: 0.65,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: 16,
        itemBuilder: (context, index) {
          return Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        },
      );
    }

    if (provider.errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40.0),
          child: Column(
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.red),
              const SizedBox(height: 16),
              Text(provider.errorMessage, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => provider.fetchHampers(),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: maxExtent,
        childAspectRatio: 0.65,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: provider.hampers.length,
      itemBuilder: (context, index) {
        return _buildHamperCard(context, provider.hampers[index]);
      },
    );
  }

  Widget _buildHamperCard(BuildContext context, Hamper hamper) {
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(hamper: hamper))),
      child: Card(
        elevation: 2,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Hero(
                    tag: 'hamper-${hamper.id}',
                    child: Container(
                      width: double.infinity,
                      color: AppColors.emeraldPale,
                      child: hamper.imageUrl != null && hamper.imageUrl!.isNotEmpty
                          ? (hamper.imageUrl!.startsWith('http') 
                              ? Image.network(hamper.imageUrl!, fit: BoxFit.cover)
                              : Image.file(File(hamper.imageUrl!), fit: BoxFit.cover))
                          : const Center(child: Text('🎁', style: TextStyle(fontSize: 40))),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    left: 4,
                    child: Consumer<WishlistProvider>(
                      builder: (context, wishlist, child) {
                        final isFav = wishlist.isFavorite(hamper.id!);
                        return IconButton(
                          onPressed: () => wishlist.toggleFavorite(hamper),
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? Colors.red : AppColors.emeraldDark,
                            size: 20,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(hamper.category.toUpperCase(), style: const TextStyle(color: AppColors.emeraldDark, fontSize: 8, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(hamper.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(currencyFormat.format(hamper.price), style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text('HAMPERS.ID', style: GoogleFonts.cinzel(color: AppColors.gold, fontWeight: FontWeight.bold)),
          const Text('© 2025 Hampers Ramadan Marketplace', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
        ],
      ),
    );
  }
}
