import 'package:flutter/material.dart';
import '../models/drink.dart';
import '../repositories/product_repository.dart';
import '../widgets/drink_image.dart';

class DrinkDetailPage extends StatefulWidget {
  final Drink drink;
  final Function(Drink, int) onAddToCart;

  const DrinkDetailPage({
    super.key,
    required this.drink,
    required this.onAddToCart,
  });

  @override
  State<DrinkDetailPage> createState() => _DrinkDetailPageState();
}

class _DrinkDetailPageState extends State<DrinkDetailPage> {
  final ProductRepository _repository = ProductRepository();
  int _quantity = 1;
  bool _isLoading = true;
  String? _errorMessage;
  Drink? _serverDrink;

  @override
  void initState() {
    super.initState();
    _fetchProductDetail();
  }

  Future<void> _fetchProductDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final id = widget.drink.id ?? 1;
      final apiId = id <= 194 ? id : 1;
      final fetched = await _repository.getProductDetail(apiId);

      if (mounted) {
        setState(() {
          _serverDrink = fetched;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  void _incrementQuantity() => setState(() => _quantity++);

  void _decrementQuantity() {
    if (_quantity > 1) setState(() => _quantity--);
  }

  void _showSuccessDialog(BuildContext context, String foodName, int quantity) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Berhasil Ditambahkan'),
          content: Text('Anda telah menambahkan $foodName ($quantity) ke keranjang.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.drink.name)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
                        const SizedBox(height: 12),
                        Text(_errorMessage!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _fetchProductDetail,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Card Info Produk Lokal
                      Card(
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: DrinkImage(
                                  imageUrl: widget.drink.imageUrl,
                                  height: 140,
                                  width: 140,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                widget.drink.name,
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Harga Menu: Rp ${widget.drink.price.toInt()}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Color(0xFFD6AD68),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.drink.description,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Info Hasil GET dari API DummyJSON
                      if (_serverDrink != null) ...[
                        const SizedBox(height: 12),
                        Card(
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: DrinkImage(
                                imageUrl: _serverDrink!.imageUrl,
                                width: 48,
                                height: 48,
                              ),
                            ),
                            title: Text('Server Data (ID #${_serverDrink!.id}): ${_serverDrink!.name}'),
                            subtitle: Text(
                              _serverDrink!.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 24),
                      const Text('Jumlah:', style: TextStyle(fontSize: 18)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle),
                            onPressed: _decrementQuantity,
                            iconSize: 40,
                            color: Colors.redAccent,
                          ),
                          Text(
                            '$_quantity',
                            style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle),
                            onPressed: _incrementQuantity,
                            iconSize: 40,
                            color: const Color(0xFFD6AD68),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          widget.onAddToCart(widget.drink, _quantity);
                          _showSuccessDialog(context, widget.drink.name, _quantity);
                        },
                        child: const Text(
                          'Tambah ke Keranjang',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}