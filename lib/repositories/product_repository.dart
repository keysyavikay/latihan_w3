import 'package:dio/dio.dart';
import '../models/drink.dart';
import '../services/api_service.dart';
import '../services/dio_client.dart';

class ProductRepository {
  late final ApiService _apiService;

  ProductRepository() {
    final dio = DioClient.createDio();
    _apiService = ApiService(dio);
  }

  static const Map<int, Map<String, dynamic>> _coffeeFallback = {
    1: {
      'name': 'Caramel Macchiato',
      'price': 32000.0,
      'description': 'Espresso dengan susu steamed lembut dan saus karamel.',
      'imageUrl': 'https://images.unsplash.com/photo-1485808191679-5f86510681a2?w=400',
    },
    2: {
      'name': 'Iced Americano',
      'price': 22000.0,
      'description': 'Double shot espresso disajikan dingin dengan air mineral.',
      'imageUrl': 'https://images.unsplash.com/photo-1517701550927-30cf4ba1dba5?w=400',
    },
    3: {
      'name': 'Matcha Espresso Fusion',
      'price': 35000.0,
      'description': 'Perpaduan matcha Jepang premium, susu segar, dan espresso.',
      'imageUrl': 'https://images.unsplash.com/photo-1536256263959-770b48d82b0a?w=400',
    },
    4: {
      'name': 'Cappuccino',
      'price': 26000.0,
      'description': 'Espresso klasik dengan komposisi susu dan foam yang seimbang.',
      'imageUrl': 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=400',
    },
  };

  Drink _mapToCoffeeMenu(Drink item) {
    if (_coffeeFallback.containsKey(item.id)) {
      final menu = _coffeeFallback[item.id]!;
      return item.copyWith(
        name: menu['name'] as String,
        price: menu['price'] as double,
        description: menu['description'] as String,
        imageUrl: menu['imageUrl'] as String,
      );
    }
    return item;
  }

  Future<Drink> getProductDetail(int id) async {
    try {
      final result = await _apiService.getProductDetail(id);
      return _mapToCoffeeMenu(result);
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  Future<Drink> createProduct(Drink drink) async {
    try {
      final body = drink.toJson()..remove('id');
      return await _apiService.createProduct(body);
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  Future<Drink> updateProduct(int id, Drink drink) async {
    try {
      final body = drink.toJson()..remove('id');
      return await _apiService.updateProduct(id, body);
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  Future<Drink> deleteProduct(int id) async {
    try {
      final result = await _apiService.deleteProduct(id);
      return _mapToCoffeeMenu(result);
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    }
  }

  String _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Koneksi timeout. Periksa jaringan internet Anda.';
      case DioExceptionType.connectionError:
        return 'Tidak ada koneksi internet. Pastikan Wi-Fi/data aktif.';
      case DioExceptionType.cancel:
        return 'Permintaan dibatalkan.';
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        switch (code) {
          case 400:
            return 'Data yang dikirim tidak valid (400).';
          case 401:
            return 'Akses ditolak / tidak diizinkan (401).';
          case 404:
            return 'Produk tidak ditemukan di server (404).';
          case 500:
            return 'Server sedang mengalami gangguan (500).';
          default:
            return 'Terjadi kesalahan server (Status: $code).';
        }
      default:
        return 'Terjadi kesalahan jaringan yang tidak diketahui.';
    }
  }
}