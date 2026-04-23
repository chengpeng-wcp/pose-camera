import '../../../core/network/api_client.dart';
import 'pose_library_models.dart';

class PoseLibraryApi {
  PoseLibraryApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<PoseCategory>> fetchCategories() async {
    final json = await _client.getJson('/categories') as List<dynamic>;

    return json
        .map((item) => PoseCategory.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<PoseItem>> fetchPoses({String? categoryId}) async {
    final json = await _client.getJson(
      '/poses',
      queryParameters: categoryId == null ? null : {'categoryId': categoryId},
    ) as Map<String, dynamic>;

    return ((json['items'] as List<dynamic>?) ?? const [])
        .map((item) => PoseItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
