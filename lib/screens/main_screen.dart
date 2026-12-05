import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/drink.dart';
import '../repositories/product_repository.dart';
import 'cart_page.dart';
import 'home_page.dart';
import 'add_product.dart';
import 'edit_product.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  final List<CartItem> _cartItems = [];
  final ProductRepository _repository = ProductRepository();

  static const Color background = Color(0xFF121212);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color gold = Color(0xFFD6AD68);

  final List<Drink> drinksList = [
    Drink(id: 1, name: 'Espresso', price: 18000, description: 'Single shot rich espresso.', imageUrl: 'assets/espresso.jfif'),
    Drink(id: 2, name: 'Latte', price: 22000, description: 'Smooth espresso with steamed milk.', imageUrl: 'assets/latte.jfif'),
    Drink(id: 3, name: 'Caramel Macchiato', price: 26000, description: 'Vanilla milk marked with espresso & caramel.', imageUrl: 'assets/caramel_macchiato.jfif'),
    Drink(id: 4, name: 'Mocha Frappe', price: 27000, description: 'Blended ice coffee with rich chocolate.', imageUrl: 'assets/mocha_frappe.jfif'),
    Drink(id: 5, name: 'Matcha Latte', price: 25000, description: 'Ceremonial grade matcha with creamy milk.', imageUrl: 'assets/matcha_latte.jfif'),
    Drink(id: 6, name: 'Chocolate Frappe', price: 28000, description: 'Creamy iced chocolate indulgence.', imageUrl: 'assets/chocolate_frappe.jfif'),
    Drink(id: 7, name: 'Americano', price: 20000, description: 'Espresso diluted with hot water.', imageUrl: 'assets/americano.jfif'),
    Drink(id: 8, name: 'Cappuccino', price: 23000, description: 'Equal parts espresso, steamed milk, and foam.', imageUrl: 'assets/cappuccino.jfif'),
    Drink(id: 9, name: 'Vanilla Latte', price: 24000, description: 'Classic latte infused with sweet vanilla.', imageUrl: 'assets/vanilla_latte.jfif'),
    Drink(id: 10, name: 'Peach Frappe', price: 25000, description: 'Refreshing sweet peach blended drink.', imageUrl: 'assets/peach_frappe.jfif'),
    Drink(id: 11, name: 'Strawberry Smoothie', price: 26000, description: 'Fresh strawberry creamy smoothie.', imageUrl: 'assets/strawberry_smoothie.jfif'),
  ];

  // POST: TAMBAH PRODUK VIA API
  Future<void> _addProduct(Drink newDrink) async {
    final created = await _repository.createProduct(newDrink);
    setState(() {
      // DummyJSON selalu mengembalikan id: 255 pada POST, gunakan id unik lokal jika bentrok
      final uniqueId = drinksList.any((d) => d.id == created.id)
          ? DateTime.now().millisecondsSinceEpoch
          : created.id;

      drinksList.add(
        created.copyWith(
          id: uniqueId,
          imageUrl: newDrink.imageUrl,
        ),
      );
    });
  }

  // PUT: EDIT PRODUK VIA API
  Future<void> _updateProduct(Drink updatedDrink) async {
    final id = updatedDrink.id ?? 1;
    // DummyJSON hanya punya ID 1..194 untuk PUT, fallback ke ID 1 jika produk baru lokal
    final apiId = id <= 194 ? id : 1;

    final updated = await _repository.updateProduct(apiId, updatedDrink);
    setState(() {
      final index = drinksList.indexWhere((drink) => drink.id == updatedDrink.id);
      if (index != -1) {
        drinksList[index] = updated.copyWith(
          id: updatedDrink.id,
          imageUrl: updatedDrink.imageUrl,
        );
      }
    });
  }

  // DELETE: HAPUS PRODUK VIA API
  Future<void> _deleteProduct(int id) async {
    try {
      final apiId = id <= 194 ? id : 1;
      await _repository.deleteProduct(apiId);

      setState(() {
        drinksList.removeWhere((drink) => drink.id == id);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produk berhasil dihapus dari server!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _addToCart(Drink drink, int quantity) {
    setState(() {
      final existingIndex = _cartItems.indexWhere(
        (item) => item.drink.id == drink.id,
      );
      if (existingIndex != -1) {
        _cartItems[existingIndex].quantity += quantity;
      } else {
        _cartItems.add(CartItem(drink: drink, quantity: quantity));
      }
    });
  }

  void _removeFromCart(Drink drink) {
    setState(() {
      _cartItems.removeWhere((item) => item.drink.id == drink.id);
    });
  }

  void _clearCart() {
    setState(() {
      _cartItems.clear();
    });
  }

  void _navigateToAddPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddProductPage(
          onSave: _addProduct,
        ),
      ),
    );
  }

  void _navigateToEditPage(BuildContext context, Drink drinkToEdit) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProductPage(
          existingDrink: drinkToEdit,
          onSave: _updateProduct,
        ),
      ),
    );
  }

  List<Widget> _buildPages() {
    return [
      HomePage(
        drinksList: drinksList,
        onAddToCart: _addToCart,
        onAdd: () => _navigateToAddPage(context),
        onEdit: (drink) => _navigateToEditPage(context, drink),
        onDelete: _deleteProduct,
      ),
      CartPage(
        cartItems: _cartItems,
        removeFromCart: _removeFromCart,
        onCheckout: _clearCart,
      ),
    ];
  }

  void _onItemTapped(int index) {
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildBottomNavigation() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 15),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: gold.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildNavItem(
              icon: Icons.coffee_rounded,
              label: 'Menu',
              index: 0,
            ),
          ),
          Expanded(
            child: _buildNavItem(
              icon: Icons.shopping_bag_rounded,
              label: 'Keranjang',
              index: 1,
              showBadge: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    bool showBadge = false,
  }) {
    final selected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? gold.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  color: selected ? gold : Colors.grey.shade500,
                  size: 23,
                ),
                if (showBadge && _cartItems.isNotEmpty)
                  Positioned(
                    right: -8,
                    top: -7,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                      decoration: const BoxDecoration(
                        color: gold,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${_cartItems.length}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: background,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (selected) ...[
              const SizedBox(width: 7),
              Text(
                label,
                style: const TextStyle(
                  color: gold,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = _buildPages();

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        bottom: false,
        child: pages[_selectedIndex],
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }
}