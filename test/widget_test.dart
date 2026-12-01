import 'package:amassoma_dictionary/app.dart';
import 'package:amassoma_dictionary/models/dictionary_entry.dart';
import 'package:amassoma_dictionary/services/dictionary_api.dart';
import 'package:amassoma_dictionary/widgets/acds_loader.dart';
import 'package:amassoma_dictionary/widgets/acds_logo.dart';
import 'package:amassoma_dictionary/widgets/entry_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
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
    expect(find.text('COURTESY OF ACDS · IZON LEXICON'), findsOneWidget);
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
}
