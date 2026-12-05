import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../models/drink.dart';
import '../widgets/drink_image.dart';

class CartPage extends StatefulWidget {
  final List<CartItem> cartItems;
  final Function(Drink) removeFromCart;
  final VoidCallback? onCheckout;

  const CartPage({
    super.key,
    required this.cartItems,
    required this.removeFromCart,
    this.onCheckout,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _namaController = TextEditingController();
  final _mejaController = TextEditingController();

  String? _namaError;
  String? _mejaError;

  static const Color surface = Color(0xFF1E1E1E);
  static const Color gold = Color(0xFFD6AD68);
  static const Color cream = Color(0xFFF5F0E8);

  int get totalPrice {
    return widget.cartItems.fold(
      0,
      (total, item) => total + (item.drink.price.toInt() * item.quantity),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _mejaController.dispose();
    super.dispose();
  }

  void _checkout() {
    if (widget.cartItems.isEmpty) return;

    final nama = _namaController.text.trim();
    final nomorMeja = _mejaController.text.trim();

    String? namaError;
    String? mejaError;

    if (nama.isEmpty) {
      namaError = 'Nama Pemesan tidak boleh kosong';
    }

    final meja = int.tryParse(nomorMeja);

    if (nomorMeja.isEmpty || meja == null) {
      mejaError = 'Nomor Meja harus berupa angka';
    } else if (meja < 1 || meja > 20) {
      mejaError = 'Nomor Meja harus antara 1-20';
    }

    setState(() {
      _namaError = namaError;
      _mejaError = mejaError;
    });

    if (namaError != null || mejaError != null) {
      return;
    }

    _showCheckoutDialog(
      context,
      nama,
      meja!,
    );
  }

  void _showCheckoutDialog(
    BuildContext context,
    String nama,
    int nomorMeja,
  ) {
    final checkoutTotal = totalPrice;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: surface,
          title: const Text(
            'Konfirmasi Checkout',
            style: TextStyle(color: cream),
          ),
          content: Text(
            'Nama Pemesan: $nama\n'
            'Nomor Meja: $nomorMeja\n\n'
            'Apakah Anda yakin ingin melakukan checkout '
            'sebesar Rp $checkoutTotal?',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text(
                'Batal',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: Colors.black,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();

                if (widget.onCheckout != null) {
                  widget.onCheckout!();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Checkout berhasil! Pesanan atas nama '
                        '$nama, meja $nomorMeja, senilai '
                        'Rp $checkoutTotal telah diproses.',
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Fungsi checkout belum dihubungkan.',
                      ),
                    ),
                  );
                }
              },
              child: const Text('Ya, Checkout'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Keranjang Belanja'),
      ),
      body: widget.cartItems.isEmpty
          ? const Center(
              child: Text(
                'Keranjang Masih Kosong',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: widget.cartItems.length,
                    itemBuilder: (context, index) {
                      final item = widget.cartItems[index];
                      final unitPrice = item.drink.price.toInt();

                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: DrinkImage(
                            imageUrl: item.drink.imageUrl,
                            width: 45,
                            height: 45,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(
                          item.drink.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: cream,
                          ),
                        ),
                        subtitle: Text(
                          'Rp $unitPrice x ${item.quantity}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Rp ${unitPrice * item.quantity}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: gold,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Hapus minuman',
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.redAccent,
                              ),
                              onPressed: () {
                                widget.removeFromCart(item.drink);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: surface,
                    border: Border(
                      top: BorderSide(color: gold.withOpacity(0.2)),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: _namaController,
                        style: const TextStyle(color: cream),
                        decoration: InputDecoration(
                          labelText: 'Nama Pemesan',
                          hintText: 'Masukkan nama pemesan',
                          border: const OutlineInputBorder(),
                          errorText: _namaError,
                        ),
                        onChanged: (_) {
                          if (_namaError != null) {
                            setState(() {
                              _namaError = null;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _mejaController,
                        style: const TextStyle(color: cream),
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Nomor Meja',
                          hintText: 'Masukkan nomor meja (1-20)',
                          border: const OutlineInputBorder(),
                          errorText: _mejaError,
                        ),
                        onChanged: (_) {
                          if (_mejaError != null) {
                            setState(() {
                              _mejaError = null;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: cream,
                            ),
                          ),
                          Text(
                            'Rp $totalPrice',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: gold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: gold,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: _checkout,
                          child: const Text(
                            'Checkout',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}