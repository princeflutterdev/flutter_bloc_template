import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../domain/item_model.dart';

class HomeRepository {
  HomeRepository(this._dio);

  final Dio _dio;

  Future<List<ItemModel>> fetchItems() async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/todos',
        queryParameters: const <String, Object>{'_limit': 20},
      );

      final data = response.data ?? const <dynamic>[];
      return data
          .whereType<Map<String, dynamic>>()
          .map(ItemModel.fromJson)
          .toList(growable: false);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> toggleItem(
    String id, {
    required bool isCompleted,
  }) async {
    try {
      await _dio.patch<Map<String, dynamic>>(
        '/todos/$id',
        data: <String, Object>{'completed': isCompleted},
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
