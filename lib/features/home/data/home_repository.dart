import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../domain/item_model.dart';

class HomeRepository {
  HomeRepository(this._dio);

  // Retained for live API integration once endpoints are connected.
  // ignore: unused_field
  final Dio _dio;

  Future<List<ItemModel>> fetchItems() async {
    try {
      // TODO: Replace with live GET /items endpoint.
      await Future<void>.delayed(const Duration(milliseconds: 500));

      return const <ItemModel>[
        ItemModel(
          id: '1',
          title: 'Configure API base URL',
          subtitle: 'Pass --dart-define=API_BASE_URL=... at build time.',
          isCompleted: true,
        ),
        ItemModel(
          id: '2',
          title: 'Connect auth endpoints',
          subtitle: 'Replace mock login and /me calls in AuthRepository.',
        ),
        ItemModel(
          id: '3',
          title: 'Add a new feature module',
          subtitle: 'Run ./scripts/create_feature.sh <feature_name>.',
        ),
        ItemModel(
          id: '4',
          title: 'Review BLoC unit tests',
          subtitle: 'Keep bloc_test coverage green in CI.',
        ),
      ];
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> toggleItem(String id) async {
    try {
      // TODO: Replace with live PATCH /items/$id endpoint.
      await Future<void>.delayed(const Duration(milliseconds: 250));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
