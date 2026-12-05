import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/drink.dart';

part 'api_service.g.dart';

@RestApi(baseUrl: 'https://dummyjson.com')
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  @GET('/products/{id}')
  Future<Drink> getProductDetail(@Path('id') int id);

  @POST('/products/add')
  Future<Drink> createProduct(@Body() Map<String, dynamic> body);

  @PUT('/products/{id}')
  Future<Drink> updateProduct(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/products/{id}')
  Future<Drink> deleteProduct(@Path('id') int id);
}