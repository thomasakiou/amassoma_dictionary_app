class DictionaryEntry {
  const DictionaryEntry({
    required this.id,
    required this.word,
    required this.translation,
    required this.category,
    required this.source,
    this.pronunciation,
    this.explanation,
    this.audioUrl,
    this.authorUsername,
  });

  final String id;
  final String word;
  final String translation;
  final String category;
  final String source;
  final String? pronunciation;
  final String? explanation;
  final String? audioUrl;
  final String? authorUsername;

  static final _markerPattern = RegExp(
    r'\b(?:Explanation|Breakdown):',
    caseSensitive: false,
  );

  static String _decodeEntities(String value) => value
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'");

  static String _cleanSingleLine(String raw) => _decodeEntities(
        raw.replaceAll(RegExp(r'<[^>]*>'), ' '),
      ).replaceAll(RegExp(r'\s+'), ' ').trim();

  static String _cleanMultiLine(String raw) {
    final withBreaks = raw.replaceAll(
      RegExp(r'</(?:p|div|li|h[1-6])>|<br\s*/?>', caseSensitive: false),
      '\n',
    );
    final stripped = _decodeEntities(
      withBreaks.replaceAll(RegExp(r'<[^>]*>'), ' '),
    );
    final lines = stripped
        .split('\n')
        .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
        .toList();
    return lines
        .join('\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  factory DictionaryEntry.fromJson(Map<String, dynamic> json) {
    final fromDictionary =
        json.containsKey('english_word') || json.containsKey('izon_word');
    final rawPhonetic = (json['phonetic'] ?? json['pronunciation'])?.toString();

    String? pronunciation;
    String? explanation;

    if (rawPhonetic != null && rawPhonetic.trim().isNotEmpty) {
      final markerMatch = _markerPattern.firstMatch(rawPhonetic);
      if (markerMatch != null) {
        final beforeMarker = rawPhonetic.substring(0, markerMatch.start);
        final afterMarker = rawPhonetic.substring(markerMatch.end);
        final cleanedPron = _cleanSingleLine(beforeMarker);
        final cleanedExp = _cleanMultiLine(afterMarker);
        if (cleanedPron.isNotEmpty) pronunciation = cleanedPron;
        if (cleanedExp.isNotEmpty) explanation = cleanedExp;
      } else {
        final cleanedPron = _cleanSingleLine(rawPhonetic);
        if (cleanedPron.isNotEmpty) pronunciation = cleanedPron;
      }
    }

    final explicitExplanation = json['explanation']?.toString();
    if (explicitExplanation != null && explicitExplanation.trim().isNotEmpty) {
      final cleaned = _cleanMultiLine(explicitExplanation);
      if (cleaned.isNotEmpty) explanation = cleaned;
    }

    return DictionaryEntry(
      id: json['id']?.toString() ?? '',
      word:
          (fromDictionary ? json['izon_word'] : json['word'])?.toString() ?? '',
      translation: (fromDictionary ? json['english_word'] : json['translation'])
              ?.toString() ??
          '',
      category: fromDictionary
          ? 'Dictionary'
          : json['category']?.toString() ?? 'Word',
      source: json['source']?.toString() ??
          (fromDictionary ? 'dictionary' : 'vocabulary'),
      pronunciation: pronunciation,
      explanation: explanation,
      audioUrl: json['audio_url']?.toString(),
      authorUsername: json['author_username']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'word': word,
        'translation': translation,
        'category': category,
        'source': source,
        'pronunciation': pronunciation,
        'explanation': explanation,
        'audio_url': audioUrl,
        'author_username': authorUsername,
      };
}
