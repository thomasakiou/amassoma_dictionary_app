import 'dart:async';
import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/dictionary_entry.dart';
import 'pages/alphabets_page.dart';
import 'pages/entry_detail_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/saved_page.dart';
import 'services/dictionary_api.dart';
import 'theme/oxford_theme.dart';
import 'widgets/acds_loader.dart';
import 'widgets/acds_logo.dart';
import 'widgets/entry_list_tile.dart';

class AmassomaDictionaryApp extends StatelessWidget {
  const AmassomaDictionaryApp({
    super.key,
    this.api = const DictionaryApi(),
    this.enableAudio = true,
  });

  final DictionaryApi api;
  final bool enableAudio;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Amassoma Dictionary',
      debugShowCheckedModeBanner: false,
      theme: buildOxfordTheme(),
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      home: DictionaryShell(api: api, enableAudio: enableAudio),
    );
  }
}

class DictionaryShell extends StatefulWidget {
  const DictionaryShell({
    super.key,
    this.api = const DictionaryApi(),
    this.enableAudio = true,
  });

  final DictionaryApi api;
  final bool enableAudio;

  @override
  State<DictionaryShell> createState() => _DictionaryShellState();
}

class _DictionaryShellState extends State<DictionaryShell> {
  static const _pageSize = 20;

  static const _diacritics = [
    'ẹ',
    'ọ',
    'ị',
    'ụ',
    'ñ',
    'gb',
    'kp',
    'gh',
    '\u0301',
    '\u0300',
  ];

  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final _dictionaryScrollController = ScrollController();
  final _savedIdsNotifier = ValueNotifier<List<String>>(const []);
  final _playingIdNotifier = ValueNotifier<String?>(null);

  AudioPlayer? _player;
  StreamSubscription<void>? _audioSubscription;
  SharedPreferences? _preferences;

  List<DictionaryEntry> _entries = [];
  List<String> _recentIds = [];
  String? _error;
  String? _playingAlphabet;
  String? _letter;
  String? _category;
  int _tab = 0;
  int _currentPage = 0;
  bool _checkingOnboarding = true;
  bool _showOnboarding = false;
  bool _loading = true;
  bool _englishFirst = false;
  bool _showOrthographyBar = false;

  List<String> get _savedIds => _savedIdsNotifier.value;
  String? get _playingId => _playingIdNotifier.value;

  @override
  void initState() {
    super.initState();
    if (widget.enableAudio) {
      final player = AudioPlayer();
      _player = player;
      _audioSubscription = player.onPlayerComplete.listen((_) {
        if (!mounted) return;
        _playingIdNotifier.value = null;
        setState(() => _playingAlphabet = null);
      });
    }
    _initialize();
  }

  Future<void> _initialize() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    _preferences = preferences;
    _showOnboarding = !(preferences.getBool('onboarding_completed') ?? false);
    _checkingOnboarding = false;
    _savedIdsNotifier.value =
        List<String>.from(preferences.getStringList('saved_entry_ids') ?? []);
    _recentIds =
        List<String>.from(preferences.getStringList('recent_entry_ids') ?? []);

    final cache = preferences.getString('dictionary_entries_cache');
    if (cache != null) {
      try {
        final values =
            (jsonDecode(cache) as List).whereType<Map<String, dynamic>>();
        _entries = values.map(DictionaryEntry.fromJson).toList();
      } on FormatException {
        await preferences.remove('dictionary_entries_cache');
      } on TypeError {
        await preferences.remove('dictionary_entries_cache');
      }
    }
    if (mounted) setState(() {});
    await _refresh(showLoading: _entries.isEmpty);
  }

  Future<void> _completeOnboarding() async {
    await _preferences?.setBool('onboarding_completed', true);
    if (!mounted) return;
    setState(() => _showOnboarding = false);
  }

  void _openAboutOnboarding() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => OnboardingPage(
          isReview: true,
          onContinue: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  Future<void> _refresh({bool showLoading = true}) async {
    if (showLoading && mounted) setState(() => _loading = true);
    try {
      final entries = await widget.api.fetchEntries();
      await _preferences?.setString(
        'dictionary_entries_cache',
        jsonEncode(entries.map((entry) => entry.toJson()).toList()),
      );
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _audioSubscription?.cancel();
    _player?.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    _dictionaryScrollController.dispose();
    _savedIdsNotifier.dispose();
    _playingIdNotifier.dispose();
    super.dispose();
  }

  List<DictionaryEntry> get _sortedEntries => List<DictionaryEntry>.of(_entries)
    ..sort(
      (a, b) => a.word.toLowerCase().compareTo(b.word.toLowerCase()),
    );

  DictionaryEntry? get _wordOfTheDay {
    final sorted = _sortedEntries;
    if (sorted.isEmpty) return null;
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    return sorted[dayOfYear % sorted.length];
  }

  List<DictionaryEntry> get _savedEntries =>
      _entries.where((entry) => _savedIds.contains(entry.id)).toList();

  List<DictionaryEntry> get _recentEntries => _recentIds
      .map((id) => _entries.where((entry) => entry.id == id).firstOrNull)
      .whereType<DictionaryEntry>()
      .toList();

  List<DictionaryEntry> get _searchResults {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return const [];
    final matches = _entries.where((entry) {
      final primary = (_englishFirst ? entry.translation : entry.word)
          .toLowerCase();
      final secondary = (_englishFirst ? entry.word : entry.translation)
          .toLowerCase();
      return primary.contains(query) || secondary.contains(query);
    }).toList();

    matches.sort((a, b) {
      final aPrimary =
          (_englishFirst ? a.translation : a.word).toLowerCase();
      final bPrimary =
          (_englishFirst ? b.translation : b.word).toLowerCase();
      final aStarts = aPrimary.startsWith(query);
      final bStarts = bPrimary.startsWith(query);
      if (aStarts != bStarts) return aStarts ? -1 : 1;
      return aPrimary.compareTo(bPrimary);
    });
    return matches;
  }

  List<DictionaryEntry> get _browseEntries => _sortedEntries.where((entry) {
        final startsWithLetter = _letter == null ||
            entry.word.trim().toUpperCase().startsWith(_letter!);
        final matchesCategory =
            _category == null || entry.category == _category;
        return startsWithLetter && matchesCategory;
      }).toList();

  List<DictionaryEntry> _nearbyEntriesFor(DictionaryEntry entry) {
    final sorted = _sortedEntries;
    final initial = entry.word.trim().isEmpty
        ? ''
        : entry.word.trim()[0].toUpperCase();
    return sorted
        .where(
          (candidate) =>
              candidate.id != entry.id &&
              (initial.isEmpty ||
                  candidate.word.trim().toUpperCase().startsWith(initial)),
        )
        .take(4)
        .toList();
  }

  Future<void> _toggleSaved(DictionaryEntry entry) async {
    final updated = List<String>.from(_savedIds);
    if (updated.contains(entry.id)) {
      updated.remove(entry.id);
    } else {
      updated.add(entry.id);
    }
    _savedIdsNotifier.value = updated;
    setState(() {});
    await _preferences?.setStringList('saved_entry_ids', updated);
  }

  Future<void> _clearHistory() async {
    setState(() => _recentIds = []);
    await _preferences?.setStringList('recent_entry_ids', const []);
  }

  Future<void> _openEntry(DictionaryEntry entry) async {
    _recentIds.remove(entry.id);
    _recentIds.insert(0, entry.id);
    if (_recentIds.length > 15) _recentIds = _recentIds.take(15).toList();
    await _preferences?.setStringList('recent_entry_ids', _recentIds);
    if (!mounted) return;
    setState(() {});
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => EntryDetailPage(
          entry: entry,
          nearbyEntries: _nearbyEntriesFor(entry),
          savedIdsListenable: _savedIdsNotifier,
          playingIdListenable: _playingIdNotifier,
          onToggleSaved: _toggleSaved,
          onPlayAudio: _playAudio,
          onOpenEntry: (nextEntry) {
            Navigator.of(context).pop();
            _openEntry(nextEntry);
          },
        ),
      ),
    );
  }

  Future<void> _playAudio(DictionaryEntry entry) async {
    final path = entry.audioUrl;
    final player = _player;
    if (path == null || path.isEmpty || player == null) return;
    try {
      await player.stop();
      _playingIdNotifier.value = entry.id;
      setState(() => _playingAlphabet = null);
      await player.play(UrlSource(widget.api.audioUri(path).toString()));
    } catch (_) {
      if (!mounted) return;
      _playingIdNotifier.value = null;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This recording could not be played.')),
      );
    }
  }

  Future<void> _playAlphabetSound(AmassomaLetter letter) async {
    final player = _player;
    if (player == null) return;
    try {
      await player.stop();
      _playingIdNotifier.value = null;
      setState(() => _playingAlphabet = letter.upper);
      await player.play(AssetSource('audio/alphabet/${letter.audioFile}'));
    } catch (_) {
      if (!mounted) return;
      setState(() => _playingAlphabet = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This letter recording could not be played.'),
        ),
      );
    }
  }

  void _insertDiacritic(String value) {
    final selection = _searchController.selection;
    final start =
        selection.isValid ? selection.start : _searchController.text.length;
    final end =
        selection.isValid ? selection.end : _searchController.text.length;
    final text = _searchController.text.replaceRange(start, end, value);
    _searchController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: start + value.length),
    );
    setState(() => _currentPage = 0);
    _searchFocus.requestFocus();
  }

  void _browseByLetterFromAlphabets(String letter) {
    _searchController.clear();
    setState(() {
      _letter = letter;
      _category = null;
      _currentPage = 0;
      _tab = 0;
    });
    _scrollDictionaryToTop();
  }

  void _scrollDictionaryToTop() {
    if (_dictionaryScrollController.hasClients) {
      _dictionaryScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  void _goToPage(int page) {
    setState(() => _currentPage = page);
    _scrollDictionaryToTop();
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingOnboarding) {
      return const Scaffold(
        backgroundColor: OxfordColors.canvas,
        body: Center(
          child: AcdsLoader(
            label: 'Amassoma Cultural & Development Society (ACDS)',
          ),
        ),
      );
    }

    if (_showOnboarding) {
      return OnboardingPage(onContinue: _completeOnboarding);
    }

    final pages = [
      _dictionaryPage(),
      AlphabetsPage(
        playingLetter: _playingAlphabet,
        onPlayLetter: _playAlphabetSound,
        onBrowseLetter: _browseByLetterFromAlphabets,
      ),
      SavedPage(
        savedEntries: _savedEntries,
        recentEntries: _recentEntries,
        savedIds: _savedIds,
        playingId: _playingId,
        onOpenEntry: _openEntry,
        onToggleSaved: _toggleSaved,
        onPlayAudio: _playAudio,
        onClearHistory: _clearHistory,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            const AcdsLogo(size: 40),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Amassoma Dictionary',
                    style: GoogleFonts.merriweather(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    'COURTESY OF ACDS · IZON LEXICON',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: Color(0xFFB7C9E2),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'About ACDS',
            onPressed: _openAboutOnboarding,
            icon: const Icon(Icons.info_outline, size: 21),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Center(
                child: AcdsLoader(
                  compact: true,
                  onDark: true,
                  label: null,
                ),
              ),
            )
          else
            IconButton(
              tooltip: 'Sync dictionary',
              onPressed: () => _refresh(),
              icon: const Icon(Icons.sync, size: 21),
            ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        top: false,
        child: IndexedStack(index: _tab, children: pages),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: OxfordColors.hairline)),
        ),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (index) => setState(() => _tab = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Dictionary',
            ),
            NavigationDestination(
              icon: Icon(Icons.record_voice_over_outlined),
              selectedIcon: Icon(Icons.record_voice_over),
              label: 'Alphabets',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_border),
              selectedIcon: Icon(Icons.bookmark),
              label: 'Saved',
            ),
          ],
        ),
      ),
    );
  }

  Widget _dictionaryPage() {
    final query = _searchController.text.trim();
    final categories = _entries.map((entry) => entry.category).toSet().toList()
      ..sort();
    final activeItems = query.isNotEmpty ? _searchResults : _browseEntries;
    final totalPages =
        activeItems.isEmpty ? 1 : (activeItems.length / _pageSize).ceil();
    final safePage = _currentPage.clamp(0, totalPages - 1);
    final startIndex = safePage * _pageSize;
    final endIndex = (startIndex + _pageSize).clamp(0, activeItems.length);
    final pagedItems = activeItems.isEmpty
        ? const <DictionaryEntry>[]
        : activeItems.sublist(startIndex, endIndex);

    return Column(
      children: [
        _searchHeader(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _refresh(showLoading: false),
            color: OxfordColors.navy,
            child: CustomScrollView(
              controller: _dictionaryScrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (_error != null) SliverToBoxAdapter(child: _errorNotice()),
                if (_loading && _entries.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: OxfordColors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: OxfordColors.hairline),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AcdsLoader(compact: true, label: null),
                          SizedBox(width: 12),
                          Text(
                            'Updating lexicon...',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: OxfordColors.mutedInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (query.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: _listSectionHeader(
                      'Search results',
                      trailing: '${_searchResults.length} found',
                    ),
                  ),
                  if (_searchResults.isEmpty)
                    SliverToBoxAdapter(
                      child: _emptyNotice(
                        'No matching entries for "$query". Try switching Amassoma ↔ English or check the spelling.',
                      ),
                    )
                  else ...[
                    _sliverEntryList(
                      pagedItems,
                      englishPrimary: _englishFirst,
                    ),
                    if (totalPages > 1)
                      SliverToBoxAdapter(
                        child: _paginationBar(
                          page: safePage,
                          totalPages: totalPages,
                          startItem: startIndex + 1,
                          endItem: endIndex,
                          totalItems: activeItems.length,
                        ),
                      ),
                  ],
                ] else ...[
                  if (_loading && _entries.isEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(child: AcdsLoader()),
                      ),
                    )
                  else ...[
                    if (_wordOfTheDay != null &&
                        _letter == null &&
                        safePage == 0)
                      SliverToBoxAdapter(
                        child: _wordOfTheDayCard(_wordOfTheDay!),
                      ),
                    SliverToBoxAdapter(
                      child: _listSectionHeader(
                        _letter == null
                            ? 'A–Z Dictionary'
                            : 'Words starting with $_letter',
                        trailing: '${_browseEntries.length} words',
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _azFilterBar(categories),
                      ),
                    ),
                    if (_browseEntries.isEmpty)
                      SliverToBoxAdapter(
                        child: _emptyNotice(
                          _entries.isEmpty
                              ? 'No approved vocabulary is available yet.'
                              : 'No words match this filter.',
                        ),
                      )
                    else ...[
                      _sliverEntryList(pagedItems),
                      if (totalPages > 1)
                        SliverToBoxAdapter(
                          child: _paginationBar(
                            page: safePage,
                            totalPages: totalPages,
                            startItem: startIndex + 1,
                            endItem: endIndex,
                            totalItems: activeItems.length,
                          ),
                        ),
                    ],
                  ],
                ],
                SliverToBoxAdapter(child: _acdsColophon()),
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _searchHeader() {
    return Container(
      color: OxfordColors.navy,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: OxfordColors.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const SizedBox(width: 12),
                const Icon(
                  Icons.search,
                  color: OxfordColors.mutedInk,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocus,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() => _currentPage = 0),
                    style: const TextStyle(
                      fontSize: 15,
                      color: OxfordColors.ink,
                    ),
                    decoration: InputDecoration(
                      hintText: _englishFirst
                          ? 'Search English → Amassoma...'
                          : 'Search Amassoma → English...',
                      hintStyle: const TextStyle(
                        color: OxfordColors.mutedInk,
                        fontSize: 14.5,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    tooltip: 'Clear search',
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _currentPage = 0);
                    },
                    icon: const Icon(
                      Icons.close,
                      size: 19,
                      color: OxfordColors.mutedInk,
                    ),
                  ),
                IconButton(
                  tooltip: 'Special Amassoma letters',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(
                    () => _showOrthographyBar = !_showOrthographyBar,
                  ),
                  icon: Icon(
                    Icons.keyboard_alt_outlined,
                    size: 20,
                    color: _showOrthographyBar
                        ? OxfordColors.navy
                        : OxfordColors.mutedInk,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _directionPill(
                label: 'Amassoma → English',
                selected: !_englishFirst,
                onTap: () => setState(() {
                  _englishFirst = false;
                  _currentPage = 0;
                }),
              ),
              const SizedBox(width: 8),
              _directionPill(
                label: 'English → Amassoma',
                selected: _englishFirst,
                onTap: () => setState(() {
                  _englishFirst = true;
                  _currentPage = 0;
                }),
              ),
            ],
          ),
          if (_showOrthographyBar) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _diacritics.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final value = _diacritics[index];
                  final label = value == '\u0301'
                      ? '´'
                      : value == '\u0300'
                          ? '`'
                          : value;
                  return SizedBox(
                    width: value.length > 1 ? 42 : 34,
                    child: OutlinedButton(
                      onPressed: () => _insertDiacritic(value),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: OxfordColors.navyDark,
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF2B4C77)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _directionPill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? OxfordColors.navy : const Color(0xFFD0DCEB),
          ),
        ),
      ),
    );
  }

  Widget _wordOfTheDayCard(DictionaryEntry entry) {
    final saved = _savedIds.contains(entry.id);
    final playing = _playingId == entry.id;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Material(
        color: OxfordColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: OxfordColors.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openEntry(entry),
          child: Container(
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: OxfordColors.navy, width: 4),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: OxfordColors.blueTint,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'WORD OF THE DAY',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: OxfordColors.navy,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (entry.audioUrl?.isNotEmpty == true)
                      IconButton(
                        tooltip: playing ? 'Playing' : 'Listen',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _playAudio(entry),
                        color: OxfordColors.blue,
                        icon: Icon(
                          playing ? Icons.graphic_eq : Icons.volume_up_outlined,
                          size: 20,
                        ),
                      ),
                    IconButton(
                      tooltip: saved ? 'Remove bookmark' : 'Bookmark word',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _toggleSaved(entry),
                      color: saved ? OxfordColors.gold : OxfordColors.mutedInk,
                      icon: Icon(
                        saved ? Icons.bookmark : Icons.bookmark_border,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  entry.word,
                  style: GoogleFonts.merriweather(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: OxfordColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      entry.category.toLowerCase(),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontStyle: FontStyle.italic,
                        color: OxfordColors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (entry.pronunciation?.isNotEmpty == true)
                      Text(
                        entry.pronunciation!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: OxfordColors.mutedInk,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  entry.translation,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.45,
                    color: OxfordColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                const Row(
                  children: [
                    Text(
                      'View full entry',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: OxfordColors.blue,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward,
                      size: 14,
                      color: OxfordColors.blue,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _azFilterBar(List<String> categories) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _letterFilterPill(null, 'All'),
              ...amassomaAlphabet.map(
                (letter) => _letterFilterPill(letter.upper, letter.upper),
              ),
            ],
          ),
        ),
        if (categories.length > 1) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _categoryFilterPill(null, 'All types'),
                ...categories.map((cat) => _categoryFilterPill(cat, cat)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _letterFilterPill(String? value, String label) {
    final selected = _letter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: OutlinedButton(
        onPressed: () => setState(() {
          _letter = value;
          _currentPage = 0;
        }),
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? OxfordColors.navy : OxfordColors.surface,
          foregroundColor: selected ? Colors.white : OxfordColors.ink,
          side: BorderSide(
            color: selected ? OxfordColors.navy : OxfordColors.hairline,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          minimumSize: const Size(38, 34),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _categoryFilterPill(String? value, String label) {
    final selected = _category == value;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        visualDensity: VisualDensity.compact,
        onSelected: (_) => setState(() {
          _category = value;
          _currentPage = 0;
        }),
        labelStyle: TextStyle(
          color: selected ? OxfordColors.navy : OxfordColors.mutedInk,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
        backgroundColor: OxfordColors.surface,
        selectedColor: OxfordColors.blueTint,
        side: BorderSide(
          color: selected ? OxfordColors.blue : OxfordColors.hairline,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _listSectionHeader(String title, {String? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: OxfordColors.navy,
                  ),
            ),
          ),
          if (trailing != null)
            Text(
              trailing,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: OxfordColors.mutedInk,
              ),
            ),
        ],
      ),
    );
  }

  Widget _sliverEntryList(
    List<DictionaryEntry> entries, {
    bool englishPrimary = false,
  }) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList.builder(
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final entry = entries[index];
          final isFirst = index == 0;
          final isLast = index == entries.length - 1;
          final radius = BorderRadius.vertical(
            top: isFirst ? const Radius.circular(10) : Radius.zero,
            bottom: isLast ? const Radius.circular(10) : Radius.zero,
          );
          return Container(
            decoration: BoxDecoration(
              color: OxfordColors.surface,
              borderRadius: radius,
              border: Border(
                left: const BorderSide(color: OxfordColors.hairline),
                right: const BorderSide(color: OxfordColors.hairline),
                top: isFirst
                    ? const BorderSide(color: OxfordColors.hairline)
                    : BorderSide.none,
                bottom: isLast
                    ? const BorderSide(color: OxfordColors.hairline)
                    : BorderSide.none,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  EntryListTile(
                    entry: entry,
                    isSaved: _savedIds.contains(entry.id),
                    isPlaying: _playingId == entry.id,
                    englishPrimary: englishPrimary,
                    onTap: () => _openEntry(entry),
                    onToggleSaved: () => _toggleSaved(entry),
                    onPlayAudio: entry.audioUrl?.isNotEmpty == true
                        ? () => _playAudio(entry)
                        : null,
                  ),
                  if (!isLast) const Divider(indent: 16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _paginationBar({
    required int page,
    required int totalPages,
    required int startItem,
    required int endItem,
    required int totalItems,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: OxfordColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: OxfordColors.hairline),
        ),
        child: Row(
          children: [
            OutlinedButton.icon(
              onPressed: page > 0 ? () => _goToPage(page - 1) : null,
              icon: const Icon(Icons.chevron_left, size: 18),
              label: const Text('Previous'),
              style: OutlinedButton.styleFrom(
                foregroundColor: OxfordColors.navy,
                side: const BorderSide(color: OxfordColors.hairline),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Page ${page + 1} of $totalPages',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: OxfordColors.navy,
                    ),
                  ),
                  Text(
                    '$startItem–$endItem of $totalItems',
                    style: const TextStyle(
                      fontSize: 11,
                      color: OxfordColors.mutedInk,
                    ),
                  ),
                ],
              ),
            ),
            OutlinedButton.icon(
              onPressed:
                  page < totalPages - 1 ? () => _goToPage(page + 1) : null,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.chevron_right, size: 18),
              label: const Text('Next'),
              style: OutlinedButton.styleFrom(
                foregroundColor: OxfordColors.navy,
                side: const BorderSide(color: OxfordColors.hairline),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _acdsColophon() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Material(
        color: OxfordColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: OxfordColors.hairline),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: _openAboutOnboarding,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                AcdsLogo(
                  size: 42,
                  backgroundColor: OxfordColors.navy,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'A product of Amassoma Cultural & Development Society (ACDS)',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: OxfordColors.mutedInk,
                      height: 1.35,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: OxfordColors.mutedInk,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyNotice(String message) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: OxfordColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: OxfordColors.hairline),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: OxfordColors.mutedInk,
          height: 1.45,
        ),
      ),
    );
  }

  Widget _errorNotice() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
      decoration: BoxDecoration(
        color: OxfordColors.errorBg,
        border: Border.all(color: OxfordColors.errorBorder),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, size: 18, color: OxfordColors.errorInk),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              _entries.isEmpty
                  ? 'Could not reach the dictionary. $_error'
                  : 'Offline mode: showing saved dictionary entries.',
              style: const TextStyle(
                fontSize: 12.5,
                color: OxfordColors.errorInk,
                height: 1.35,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Retry',
            visualDensity: VisualDensity.compact,
            onPressed: () => _refresh(),
            icon: const Icon(
              Icons.refresh,
              size: 19,
              color: OxfordColors.errorInk,
            ),
          ),
        ],
      ),
    );
  }
}
