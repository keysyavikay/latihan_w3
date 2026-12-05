import 'package:flutter/material.dart';
import '../models/drink.dart';
import '../widgets/drink_image.dart';
import 'drink_detail_page.dart';

class HomePage extends StatelessWidget {
  final List<Drink> drinksList;
  final Function(Drink, int) onAddToCart;
  final VoidCallback onAdd;
  final Function(Drink) onEdit;
  final Function(int) onDelete;

  const HomePage({
    super.key,
    required this.drinksList,
    required this.onAddToCart,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  static const Color background = Color(0xFF121212);
  static const Color surface = Color(0xFF222222);
  static const Color gold = Color(0xFFD6AD68);
  static const Color cream = Color(0xFFF5F0E8);

  String formatPrice(double price) {
    return 'Rp ${price.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  void _confirmDelete(BuildContext context, Drink drink) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: surface,
          title: const Text(
            'Hapus Produk?',
            style: TextStyle(color: cream),
          ),
          content: Text(
            'Yakin ingin menghapus ${drink.name}?',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Batal',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                onDelete(drink.id ?? 1);
                Navigator.pop(dialogContext);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    Drink drink,
    int index,
  ) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(drink.id ?? index),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(
        milliseconds: 350 + (index % 8) * 60,
      ),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 15 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: gold.withOpacity(0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // FOTO MINUMAN
            SizedBox(
              width: double.infinity,
              height: 360,
              child: DrinkImage(
                imageUrl: drink.imageUrl,
                fit: BoxFit.cover,
              ),
            ),

            // INFORMASI DAN TOMBOL
            Padding(
              padding: const EdgeInsets.fromLTRB(7, 7, 7, 3),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NAMA MINUMAN
                  Text(
                    drink.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: cream,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),

                  const SizedBox(height: 4),

                  // HARGA
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      formatPrice(drink.price),
                      style: const TextStyle(
                        color: gold,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // DETAIL DAN TAMBAH
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 27,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              foregroundColor: gold,
                              side: const BorderSide(color: gold),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DrinkDetailPage(
                                    drink: drink,
                                    onAddToCart: onAddToCart,
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              'Detail',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 4),

                      SizedBox(
                        width: 27,
                        height: 27,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            backgroundColor: gold,
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          onPressed: () {
                            onAddToCart(drink, 1);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${drink.name} ditambahkan ke keranjang!',
                                ),
                                duration: const Duration(seconds: 1),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          child: const Icon(
                            Icons.add,
                            size: 17,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  // EDIT DAN HAPUS
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 27,
                          child: OutlinedButton(
                            onPressed: () => onEdit(drink),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              foregroundColor: Colors.blueAccent,
                              side: const BorderSide(
                                color: Colors.blueAccent,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: const Icon(
                              Icons.edit,
                              size: 15,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 5),

                      Expanded(
                        child: SizedBox(
                          height: 27,
                          child: OutlinedButton(
                            onPressed: () {
                              _confirmDelete(context, drink);
                            },
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              foregroundColor: Colors.redAccent,
                              side: const BorderSide(
                                color: Colors.redAccent,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: const Icon(
                              Icons.delete,
                              size: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      // APP BAR
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'TAYARAMA COFFEE',
          style: TextStyle(
            color: gold,
            fontSize: 19,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),

      // TOMBOL TAMBAH PRODUK
      floatingActionButton: FloatingActionButton(
        backgroundColor: gold,
        foregroundColor: Colors.black,
        elevation: 5,
        onPressed: onAdd,
        child: const Icon(Icons.add),
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            const Text(
              'Discover Your Favorite',
              style: TextStyle(
                color: cream,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Enjoy every sip of your favorite coffee.',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 18),

            // JUDUL MENU
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Our Menu',
                  style: TextStyle(
                    color: cream,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${drinksList.length} Products',
                  style: const TextStyle(
                    color: gold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // GRID MENU
            Expanded(
              child: drinksList.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada produk',
                        style: TextStyle(
                          color: Colors.white54,
                        ),
                      ),
                    )
                  : GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: drinksList.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 7.0,
                        mainAxisSpacing: 10,
                        mainAxisExtent: 360 +
                            (7 + 36 + 4 + 14 + 6 + 27 + 5 + 27 + 3),
                      ),
                      itemBuilder: (context, index) {
                        return _buildProductCard(
                          context,
                          drinksList[index],
                          index,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}