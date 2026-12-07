import 'dart:convert';

import 'package:http/http.dart' as http;

import 'local_plan_store.dart';
import 'plan.dart';

class PlanApiException implements Exception {
  const PlanApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class PlanApi {
  PlanApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl =
          (baseUrl ??
                  const String.fromEnvironment(
                    'API_BASE_URL',
                    defaultValue: 'http://10.0.2.2:3000/api',
                  ))
              .replaceFirst(RegExp(r'/$'), '');

  final http.Client _client;
  final String _baseUrl;
  static const _timeout = Duration(seconds: 8);

  Future<List<Plan>> getPlans() async {
    final response = await _client
        .get(Uri.parse('$_baseUrl/plans'))
        .timeout(_timeout);
    final data = _decode(response, expectedStatus: 200);
    final list = data['data'];
    if (list is! List)
      throw const PlanApiException(
        'The server returned an invalid plans response.',
      );
    try {
      return list.map((item) {
        if (item is! Map)
          throw const FormatException('Plan record is not an object.');
        return Plan.fromJson(Map<String, dynamic>.from(item));
      }).toList();
    } catch (_) {
      throw const PlanApiException(
        'The server returned an invalid plan record.',
      );
    }
  }

  Future<void> apply(SyncMutation mutation) async {
    final uri = Uri.parse(
      '$_baseUrl/plans/${Uri.encodeComponent(mutation.planId)}',
    );
    switch (mutation.method) {
      case 'POST':
        final response = await _client
            .post(
              Uri.parse('$_baseUrl/plans'),
              headers: _headers,
              body: mutation.body,
            )
            .timeout(_timeout);
        _decode(response, expectedStatus: 201, alsoAccept: const {200});
        return;
      case 'PUT':
        final response = await _client
            .put(uri, headers: _headers, body: mutation.body)
            .timeout(_timeout);
        if (response.statusCode == 404 && mutation.body != null) {
          final retry = await _client
              .post(
                Uri.parse('$_baseUrl/plans'),
                headers: _headers,
                body: mutation.body,
              )
              .timeout(_timeout);
          _decode(retry, expectedStatus: 201, alsoAccept: const {200});
        } else {
          _decode(response, expectedStatus: 200);
        }
        return;
      case 'DELETE':
        final response = await _client
            .delete(uri, headers: _headers)
            .timeout(_timeout);
        if (response.statusCode != 404) _decode(response, expectedStatus: 200);
        return;
      default:
        throw PlanApiException('Unsupported queued method: ${mutation.method}');
    }
  }

  Map<String, String> get _headers => const {
    'content-type': 'application/json',
  };

  Map<String, dynamic> _decode(
    http.Response response, {
    required int expectedStatus,
    Set<int> alsoAccept = const {},
  }) {
    final accepted = {expectedStatus, ...alsoAccept};
    dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      if (accepted.contains(response.statusCode) && response.body.isEmpty)
        return const {};
      throw PlanApiException(
        'The server returned an invalid response.',
        statusCode: response.statusCode,
      );
    }
    if (!accepted.contains(response.statusCode)) {
      final message = decoded is Map && decoded['error'] is String
          ? decoded['error'] as String
          : 'Request failed with HTTP ${response.statusCode}.';
      throw PlanApiException(message, statusCode: response.statusCode);
    }
    if (decoded is! Map<String, dynamic>) {
      throw PlanApiException(
        'The server returned an invalid response shape.',
        statusCode: response.statusCode,
      );
    }
    return decoded;
  }

  void close() => _client.close();
}
