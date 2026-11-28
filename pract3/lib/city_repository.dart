import 'package:dio/dio.dart';

class CityRepository {
  final Dio _dio;

  CityRepository(this._dio);

  Future<Map<String, dynamic>> fetchCityInfo(String cityName) async {
    final response = await _dio.get(
      'city',
      queryParameters: {'name': cityName},
    );
    
    final List<dynamic> data = response.data;
    if (data.isEmpty) {
      throw Exception('Город не найден');
    }
    
    return data[0] as Map<String, dynamic>;
  }
}