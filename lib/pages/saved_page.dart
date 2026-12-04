import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/dictionary_entry.dart';
import '../theme/oxford_theme.dart';
import '../widgets/entry_list_tile.dart';

class SavedPage extends StatefulWidget {
  const SavedPage({
    super.key,
    required this.savedEntries,
    required this.recentEntries,
    required this.savedIds,
    required this.playingId,
    required this.onOpenEntry,
    required this.onToggleSaved,
    required this.onPlayAudio,
    required this.onClearHistory,
    this.sharingId,
    this.onShareEntry,
  });

  final List<DictionaryEntry> savedEntries;
  final List<DictionaryEntry> recentEntries;
  final List<String> savedIds;
  final String? playingId;
  final ValueChanged<DictionaryEntry> onOpenEntry;
  final ValueChanged<DictionaryEntry> onToggleSaved;
  final ValueChanged<DictionaryEntry> onPlayAudio;
  final VoidCallback onClearHistory;
  final String? sharingId;
  final ValueChanged<DictionaryEntry>? onShareEntry;

  @override
  State<SavedPage> createState() => _SavedPageState();
}

class _SavedPageState extends State<SavedPage> {
  bool _showHistory = false;

  @override
  Widget build(BuildContext context) {
    final entries = _showHistory ? widget.recentEntries : widget.savedEntries;

    return Column(
      children: [
        Container(
          width: double.infinity,
          color: OxfordColors.navy,
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Personal Notebook',
                style: GoogleFonts.merriweather(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Bookmarked words and recent lookups stored on your device.',
                style: TextStyle(
                  color: Color(0xFFD0DCEB),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        Container(
          color: OxfordColors.surface,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              ChoiceChip(
                label: Text('Bookmarks (${widget.savedEntries.length})'),
                selected: !_showHistory,
                showCheckmark: false,
                onSelected: (_) => setState(() => _showHistory = false),
                labelStyle: TextStyle(
                  color: !_showHistory ? Colors.white : OxfordColors.ink,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: OxfordColors.canvas,
                selectedColor: OxfordColors.navy,
                side: BorderSide(
                  color: !_showHistory
                      ? OxfordColors.navy
                      : OxfordColors.hairline,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text('History (${widget.recentEntries.length})'),
                selected: _showHistory,
                showCheckmark: false,
                onSelected: (_) => setState(() => _showHistory = true),
                labelStyle: TextStyle(
                  color: _showHistory ? Colors.white : OxfordColors.ink,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: OxfordColors.canvas,
                selectedColor: OxfordColors.navy,
                side: BorderSide(
                  color:
                      _showHistory ? OxfordColors.navy : OxfordColors.hairline,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const Spacer(),
              if (_showHistory && widget.recentEntries.isNotEmpty)
                TextButton(
                  onPressed: widget.onClearHistory,
                  style: TextButton.styleFrom(
                    foregroundColor: OxfordColors.blue,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Clear'),
                ),
            ],
          ),
        ),
        const Divider(),
        Expanded(
          child: entries.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _showHistory
                              ? Icons.history
                              : Icons.bookmark_border,
                          size: 40,
                          color: OxfordColors.mutedInk,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _showHistory
                              ? 'No recent lookups yet'
                              : 'No bookmarked words yet',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _showHistory
                              ? 'Words you open in the dictionary will appear here.'
                              : 'Tap the bookmark icon on any word to save it here.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: OxfordColors.mutedInk,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.only(top: 10, bottom: 24),
                  itemCount: entries.length,
                  separatorBuilder: (_, __) => const Divider(indent: 16),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return Material(
                      color: OxfordColors.surface,
                      child: EntryListTile(
                        entry: entry,
                        isSaved: widget.savedIds.contains(entry.id),
                        isPlaying: widget.playingId == entry.id,
                        isSharing: widget.sharingId == entry.id,
                        onTap: () => widget.onOpenEntry(entry),
                        onToggleSaved: () => widget.onToggleSaved(entry),
                        onPlayAudio: entry.audioUrl?.isNotEmpty == true
                            ? () => widget.onPlayAudio(entry)
                            : null,
                        onShare: widget.onShareEntry != null
                            ? () => widget.onShareEntry!(entry)
                            : null,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
