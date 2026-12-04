import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/dictionary_entry.dart';

const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://vmi2848672.contaboserver.net/amassoma',
);

class DictionaryApi {
  const DictionaryApi({http.Client? client}) : _client = client;

  static const _pageSize = 100;

  final http.Client? _client;

  Future<List<DictionaryEntry>> fetchEntries() async {
    final client = _client ?? http.Client();
    try {
      final results = await Future.wait([
        _fetchSafely(() => _fetchAllPages(client, '/dictionary', 'words')),
        _fetchSafely(
          () => _fetchAllPages(client, '/api/learning/vocabulary', 'items'),
        ),
      ]);

      final entries = <DictionaryEntry>[];
      Object? lastError;
      var anySucceeded = false;

      for (final result in results) {
        if (result.entries != null) {
          entries.addAll(result.entries!);
          anySucceeded = true;
        } else if (result.error != null) {
          lastError = result.error;
        }
      }

      if (!anySucceeded && lastError != null) {
        throw lastError;
      }
      return entries;
    } finally {
      if (_client == null) client.close();
    }
  }

  Future<({List<DictionaryEntry>? entries, Object? error})> _fetchSafely(
    Future<List<DictionaryEntry>> Function() loader,
  ) async {
    try {
      return (entries: await loader(), error: null);
    } catch (error) {
      return (entries: null, error: error);
    }
  }

  Future<List<DictionaryEntry>> _fetchAllPages(
    http.Client client,
    String endpoint,
    String listKey,
  ) async {
    final collected = <DictionaryEntry>[];
    var skip = 0;

    while (true) {
      final uri = Uri.parse('$apiBaseUrl$endpoint?skip=$skip&limit=$_pageSize');
      final response =
          await client.get(uri).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw Exception(
          'The dictionary service returned ${response.statusCode}.',
        );
      }

      final payload = jsonDecode(utf8.decode(response.bodyBytes));
      if (payload is! Map<String, dynamic> || payload[listKey] is! List) {
        throw const FormatException(
          'The dictionary response has an unexpected format.',
        );
      }

      final rawItems = payload[listKey] as List;
      final page = rawItems
          .whereType<Map<String, dynamic>>()
          .map(DictionaryEntry.fromJson)
          .where((entry) => entry.id.isNotEmpty && entry.word.isNotEmpty)
          .toList(growable: false);
      collected.addAll(page);
      skip += rawItems.length;

      final total = (payload['total'] as num?)?.toInt();
      if (rawItems.isEmpty ||
          rawItems.length < _pageSize ||
          (total != null && skip >= total)) {
        break;
      }
    }

    return collected;
  }

  Uri audioUri(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Uri.parse(path);
    }
    final base = Uri.parse(apiBaseUrl);
    final basePath = base.path.replaceFirst(RegExp(r'/$'), '');
    final assetPath = path.startsWith('/') ? path : '/$path';
    final alreadyPrefixed =
        basePath.isEmpty || assetPath.startsWith('$basePath/');
    if (basePath.isNotEmpty && !alreadyPrefixed) {
      return base.resolve('$basePath$assetPath');
    }
    return base.resolve(assetPath);
  }
}
