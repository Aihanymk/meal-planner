import 'dart:developer';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_field_exception.dart';
import 'plan_entry.dart';
import 'plan_repository.dart';

class HttpPlanRepository implements PlanRepository {
  HttpPlanRepository(this._api, {String basePath = '/api/v1'})
    : _path = '$basePath/plans';

  final ApiClient _api;
  final String _path;

  @override
  Future<List<PlanEntry>> getAll() async {
    final response = await _api.get(_path);
    final body = _api.decode(response);
    return _parse(
      () => [
        for (final e in body as List<dynamic>)
          PlanEntry.fromJson(e as Map<String, dynamic>),
      ],
    );
  }

  @override
  Future<PlanEntry> create(PlanEntry entry) async {
    final response = await _api.post(_path, entry.toJson()..remove('id'));
    _expect(response.statusCode, {201}, 'create');
    return _parse(
      () => PlanEntry.fromJson(_api.decode(response) as Map<String, dynamic>),
    );
  }

  @override
  Future<PlanEntry> update(PlanEntry entry) async {
    final id = entry.id;
    if (id == null) {
      throw const BadResponseException('plans: update without an id');
    }
    final response = await _api.put('$_path/$id', entry.toJson());
    _expect(response.statusCode, {200}, 'update');
    return _parse(
      () => PlanEntry.fromJson(_api.decode(response) as Map<String, dynamic>),
    );
  }

  @override
  Future<void> delete(String id) async {
    final response = await _api.delete('$_path/$id');
    _expect(response.statusCode, {200, 204}, 'delete');
  }

  void _expect(int status, Set<int> allowed, String action) {
    if (!allowed.contains(status)) {
      throw BadResponseException('plans.$action: HTTP $status');
    }
  }

  T _parse<T>(T Function() build) {
    try {
      return build();
    } on JsonFieldException catch (e, st) {
      log('plans: $e', name: 'api', error: e, stackTrace: st);
      throw BadResponseException('plans.$e');
    } on TypeError catch (e, st) {
      log('plans: $e', name: 'api', error: e, stackTrace: st);
      throw BadResponseException('plans: $e');
    }
  }
}
