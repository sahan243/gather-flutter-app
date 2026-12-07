import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'event.dart';

final eventsProvider = FutureProvider<List<Event>>((ref) async {
  final client = http.Client();
  ref.onDispose(client.close);
  final baseUrl = const String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api',
  ).replaceFirst(RegExp(r'/$'), '');

  try {
    final response = await client
        .get(Uri.parse('$baseUrl/events'))
        .timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) return sampleEvents;
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map || decoded['data'] is! List) return sampleEvents;
    return (decoded['data'] as List)
        .map((item) => Event.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  } catch (_) {
    return sampleEvents;
  }
});
