import 'dart:convert';
import 'dart:io';

import 'package:amassoma_dictionary/app.dart';
import 'package:amassoma_dictionary/models/dictionary_entry.dart';
import 'package:amassoma_dictionary/services/dictionary_api.dart';
import 'package:amassoma_dictionary/services/entry_share_service.dart';
import 'package:amassoma_dictionary/services/notification_service.dart';
import 'package:amassoma_dictionary/widgets/acds_loader.dart';
import 'package:amassoma_dictionary/widgets/acds_logo.dart';
import 'package:amassoma_dictionary/widgets/entry_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDictionaryApi extends DictionaryApi {
  const _FakeDictionaryApi(this.entries);

  final List<DictionaryEntry> entries;

  @override
  Future<List<DictionaryEntry>> fetchEntries() async => entries;
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('maps a vocabulary table response', () {
    final entry = DictionaryEntry.fromJson({
      'id': 'sample-id',
      'word': 'Bo fiyai',
      'translation': 'Come eat',
      'pronunciation': 'Boh feeyai',
      'category': 'Sentence',
      'audio_url': '/amassoma/static/example.wav',
    });

    expect(entry.id, 'sample-id');
    expect(entry.word, 'Bo fiyai');
    expect(entry.translation, 'Come eat');
    expect(entry.pronunciation, 'Boh feeyai');
    expect(entry.category, 'Sentence');
    expect(entry.source, 'vocabulary');
    expect(entry.audioUrl, '/amassoma/static/example.wav');
  });

  test('maps a dictionary table response and trims phonetic HTML', () {
    final entry = DictionaryEntry.fromJson({
      'id': 'dictionary-id',
      'english_word': 'Man',
      'izon_word': 'Owei',
      'phonetic': '<b>oh-WAY</b><div>/o.we.i/</div><p>Explanation: details</p>',
      'audio_url': null,
    });

    expect(entry.word, 'Owei');
    expect(entry.translation, 'Man');
    expect(entry.category, 'Dictionary');
    expect(entry.source, 'dictionary');
    expect(entry.pronunciation, 'oh-WAY /o.we.i/');
    expect(entry.explanation, 'details');
  });

  test('resolves dictionary audio under the API mount prefix', () {
    const api = DictionaryApi();

    expect(
      api.audioUri('/static/uploads/audio.mp3').toString(),
      '$apiBaseUrl/static/uploads/audio.mp3',
    );
    expect(
      api.audioUri('/amassoma/static/uploads/audio.mp3').toString(),
      '$apiBaseUrl/static/uploads/audio.mp3',
    );
  });

  test('fetchEntries paginates past 100 dictionary records', () async {
    final api = DictionaryApi(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/dictionary')) {
          final skip = int.parse(request.url.queryParameters['skip'] ?? '0');
          final limit = int.parse(request.url.queryParameters['limit'] ?? '100');
          final count = skip == 0 ? limit : 5;
          final words = List.generate(
            count,
            (i) => {
              'id': 'dict-${skip + i}',
              'english_word': 'English ${skip + i}',
              'izon_word': 'Izon ${skip + i}',
            },
          );
          return http.Response(
            jsonEncode({'words': words, 'total': 105}),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'vocab-1',
                'word': 'Bo fiyai',
                'translation': 'Come eat',
                'category': 'Sentence',
              }
            ],
            'total': 1,
          }),
          200,
        );
      }),
    );

    final entries = await api.fetchEntries();
    expect(entries, hasLength(106));
    expect(entries.first.id, 'dict-0');
    expect(entries[104].id, 'dict-104');
    expect(entries.last.id, 'vocab-1');
  });

  testWidgets('renders ACDS animated loader letters', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: AcdsLoader()),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('A'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('D'), findsOneWidget);
    expect(find.text('S'), findsOneWidget);
    expect(find.text('Loading Amassoma lexicon...'), findsOneWidget);
  });

  testWidgets(
      'renders ACDS onboarding, Oxford-style dictionary, alphabets, saved tabs and entry details',
      (tester) async {
    const fakeEntries = [
      DictionaryEntry(
        id: '1',
        word: 'Owei',
        translation: 'Man',
        category: 'Dictionary',
        source: 'dictionary',
        pronunciation: '/o.we.i/',
      ),
      DictionaryEntry(
        id: '2',
        word: 'Ẹrẹ',
        translation: 'Woman',
        category: 'Dictionary',
        source: 'dictionary',
        pronunciation: '/ɛ.rɛ/',
      ),
    ];

    await tester.pumpWidget(
      const AmassomaDictionaryApp(
        api: _FakeDictionaryApi(fakeEntries),
        enableAudio: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AcdsLogo), findsOneWidget);
    expect(find.text('COURTESY OF'), findsOneWidget);
    expect(
      find.text('Amassoma Cultural & Development Society (ACDS)'),
      findsOneWidget,
    );
    expect(find.text('Open Dictionary'), findsOneWidget);

    await tester.tap(find.text('Open Dictionary'));
    await tester.pumpAndSettle();

    expect(find.text('Amassoma Dictionary'), findsOneWidget);
    expect(find.byType(AcdsLogo), findsWidgets);
    expect(find.text('COURTESY OF ACDS · IZON'), findsOneWidget);
    expect(find.text('Dictionary'), findsOneWidget);
    expect(find.text('Alphabets'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('WORD OF THE DAY'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(
      find.text('A product of Amassoma Cultural & Development Society (ACDS)'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'Owei');
    await tester.pumpAndSettle();
    expect(find.text('Search results'), findsOneWidget);
    expect(find.text('Owei'), findsWidgets);

    await tester.tap(find.widgetWithText(EntryListTile, 'Owei'));
    await tester.pumpAndSettle();
    expect(find.text('Dictionary Entry'), findsOneWidget);
    expect(find.text('MEANING'), findsOneWidget);
    expect(find.text('Man'), findsOneWidget);

    await tester.tap(find.byTooltip('Bookmark word'));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Personal Notebook'), findsOneWidget);
    expect(find.text('Bookmarks (1)'), findsOneWidget);

    await tester.tap(find.text('Alphabets'));
    await tester.pumpAndSettle();
    expect(find.text('Amasomọ Gẹ / Go Yibo'), findsOneWidget);
    expect(find.text('All (28)'), findsOneWidget);
    expect(find.text('Vowels (7)'), findsOneWidget);
    expect(find.text('Consonants (18)'), findsOneWidget);
    expect(find.text('Digraphs (3)'), findsOneWidget);
    expect(find.text('Ẹ'), findsOneWidget);
    expect(find.text('GB'), findsOneWidget);
  });

  testWidgets('paginates dictionary words to 20 per page', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    final entries = List.generate(
      25,
      (index) {
        final number = (index + 1).toString().padLeft(2, '0');
        return DictionaryEntry(
          id: 'id-$number',
          word: 'Word $number',
          translation: 'Meaning $number',
          category: 'Dictionary',
          source: 'dictionary',
        );
      },
    );

    await tester.pumpWidget(
      AmassomaDictionaryApp(
        api: _FakeDictionaryApi(entries),
        enableAudio: false,
      ),
    );
    await tester.pumpAndSettle();

    final verticalScrollable = find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .first;

    expect(find.text('25 words'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Page 1 of 2'),
      300,
      scrollable: verticalScrollable,
    );
    await tester.pumpAndSettle();

    expect(find.text('Page 1 of 2'), findsOneWidget);
    expect(find.text('1–20 of 25'), findsOneWidget);
    expect(find.text('Word 21'), findsNothing);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Word 21'), findsOneWidget);
    expect(find.text('Word 01'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Page 2 of 2'),
      300,
      scrollable: verticalScrollable,
    );
    await tester.pumpAndSettle();
    expect(find.text('Page 2 of 2'), findsOneWidget);
    expect(find.text('21–25 of 25'), findsOneWidget);
  });

  test('EntryShareService formats text with and without phonetic', () {
    const withPhonetic = DictionaryEntry(
      id: '1',
      word: 'Owei',
      translation: 'Man',
      category: 'Dictionary',
      source: 'dictionary',
      pronunciation: '/o.we.i/',
    );
    const withoutPhonetic = DictionaryEntry(
      id: '2',
      word: 'Bọ',
      translation: 'Come',
      category: 'Verb',
      source: 'vocabulary',
    );

    final textWithPhonetic = EntryShareService.buildShareText(withPhonetic);
    expect(textWithPhonetic, contains('Owei (dictionary)'));
    expect(textWithPhonetic, contains('Phonetic: /o.we.i/'));
    expect(textWithPhonetic, contains('Meaning: Man'));
    expect(textWithPhonetic, contains('Shared from Amassoma Dictionary (ACDS)'));

    final textWithoutPhonetic =
        EntryShareService.buildShareText(withoutPhonetic);
    expect(textWithoutPhonetic, contains('Bọ (verb)'));
    expect(textWithoutPhonetic, isNot(contains('Phonetic:')));
    expect(textWithoutPhonetic, contains('Meaning: Come'));
  });

  test('EntryShareService attaches downloaded audio file when available',
      () async {
    final tempDir = await Directory.systemTemp.createTemp('amassoma_share_');
    addTearDown(() => tempDir.delete(recursive: true));

    ShareParams? captured;
    final service = EntryShareService(
      client: MockClient((request) async {
        expect(
          request.url.toString(),
          '$apiBaseUrl/static/uploads/owei.wav',
        );
        return http.Response.bytes([1, 2, 3, 4], 200);
      }),
      tempDirectoryProvider: () async => tempDir,
      shareInvoker: (params) async {
        captured = params;
        return const ShareResult('whatsapp', ShareResultStatus.success);
      },
    );

    const entry = DictionaryEntry(
      id: '1',
      word: 'Owei',
      translation: 'Man',
      category: 'Dictionary',
      source: 'dictionary',
      pronunciation: '/o.we.i/',
      audioUrl: '/static/uploads/owei.wav',
    );

    final result = await service.shareEntry(entry, const DictionaryApi());
    expect(result.status, ShareResultStatus.success);
    expect(captured, isNotNull);
    expect(captured!.text, contains('Phonetic: /o.we.i/'));
    expect(captured!.text, contains('Meaning: Man'));
    expect(captured!.files, hasLength(1));
    expect(captured!.files!.single.path, endsWith('owei.wav'));
    expect(File(captured!.files!.single.path).existsSync(), isTrue);
  });

  test('EntryShareService falls back to text and audio URL if download fails',
      () async {
    ShareParams? captured;
    final service = EntryShareService(
      client: MockClient((_) async => http.Response('Not found', 404)),
      shareInvoker: (params) async {
        captured = params;
        return const ShareResult('telegram', ShareResultStatus.success);
      },
    );

    const entry = DictionaryEntry(
      id: '1',
      word: 'Owei',
      translation: 'Man',
      category: 'Dictionary',
      source: 'dictionary',
      pronunciation: '/o.we.i/',
      audioUrl: '/static/uploads/owei.mp3',
    );

    await service.shareEntry(entry, const DictionaryApi());
    expect(captured, isNotNull);
    expect(captured!.files, isNull);
    expect(
      captured!.text,
      contains('Audio: $apiBaseUrl/static/uploads/owei.mp3'),
    );
  });

  testWidgets('tapping Share triggers EntryShareService from list and detail',
      (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    final sharedParams = <ShareParams>[];
    final shareService = EntryShareService(
      shareInvoker: (params) async {
        sharedParams.add(params);
        return const ShareResult('mock', ShareResultStatus.success);
      },
    );

    const fakeEntries = [
      DictionaryEntry(
        id: '1',
        word: 'Owei',
        translation: 'Man',
        category: 'Dictionary',
        source: 'dictionary',
        pronunciation: '/o.we.i/',
      ),
    ];

    await tester.pumpWidget(
      AmassomaDictionaryApp(
        api: const _FakeDictionaryApi(fakeEntries),
        shareService: shareService,
        enableAudio: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Share word').first);
    await tester.pumpAndSettle();
    expect(sharedParams, hasLength(1));
    expect(sharedParams.first.text, contains('Owei (dictionary)'));
    expect(sharedParams.first.text, contains('Phonetic: /o.we.i/'));
    expect(sharedParams.first.text, contains('Meaning: Man'));

    await tester.tap(find.widgetWithText(EntryListTile, 'Owei'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Share entry'));
    await tester.pumpAndSettle();
    expect(sharedParams, hasLength(2));
  });

  test('NotificationService.shouldPromptReminder respects install and interval',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime(2026, 12, 4, 9, 0);

    // First install: should prompt immediately.
    expect(NotificationService.shouldPromptReminder(prefs, now: now), isTrue);

    // User declined: should not prompt again before interval elapses.
    await prefs.setBool(NotificationService.prefInitialPromptDoneKey, true);
    await prefs.setInt(
      NotificationService.prefLastPromptMsKey,
      now.millisecondsSinceEpoch,
    );
    expect(
      NotificationService.shouldPromptReminder(
        prefs,
        now: now.add(const Duration(hours: 12)),
      ),
      isFalse,
    );

    // After interval (2 days): should prompt again.
    expect(
      NotificationService.shouldPromptReminder(
        prefs,
        now: now.add(const Duration(days: 2, minutes: 1)),
      ),
      isTrue,
    );
  });

  testWidgets('explanation is hidden until tapped and opens in modal sheet',
      (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    const fakeEntries = [
      DictionaryEntry(
        id: '1',
        word: 'Owei',
        translation: 'Man',
        category: 'Dictionary',
        source: 'dictionary',
        pronunciation: 'oh-WAY /o.we.i/',
        explanation: 'o sounds like oh; wei sounds like way.',
      ),
    ];

    await tester.pumpWidget(
      const AmassomaDictionaryApp(
        api: _FakeDictionaryApi(fakeEntries),
        enableAudio: false,
      ),
    );
    await tester.pumpAndSettle();

    // Hidden by default.
    expect(
      find.text('o sounds like oh; wei sounds like way.'),
      findsNothing,
    );
    expect(find.text('Explanation'), findsWidgets);

    // Tap Explanation on card/tile -> modal opens with full explanation.
    await tester.tap(find.text('Explanation').first);
    await tester.pumpAndSettle();
    expect(find.text('EXPLANATION'), findsOneWidget);
    expect(
      find.text('o sounds like oh; wei sounds like way.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('EXPLANATION'), findsNothing);
  });
}
