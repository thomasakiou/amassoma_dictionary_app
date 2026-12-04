import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/dictionary_entry.dart';
import '../theme/oxford_theme.dart';
import '../widgets/explanation_sheet.dart';

class EntryDetailPage extends StatelessWidget {
  const EntryDetailPage({
    super.key,
    required this.entry,
    required this.nearbyEntries,
    required this.savedIdsListenable,
    required this.playingIdListenable,
    required this.onToggleSaved,
    required this.onPlayAudio,
    required this.onOpenEntry,
    this.sharingIdListenable,
    this.onShareEntry,
  });

  final DictionaryEntry entry;
  final List<DictionaryEntry> nearbyEntries;
  final ValueListenable<List<String>> savedIdsListenable;
  final ValueListenable<String?> playingIdListenable;
  final ValueChanged<DictionaryEntry> onToggleSaved;
  final ValueChanged<DictionaryEntry> onPlayAudio;
  final ValueChanged<DictionaryEntry> onOpenEntry;
  final ValueListenable<String?>? sharingIdListenable;
  final ValueChanged<DictionaryEntry>? onShareEntry;

  Future<void> _copyEntry(BuildContext context) async {
    final buffer = StringBuffer()..writeln(entry.word);
    if (entry.pronunciation?.isNotEmpty == true) {
      buffer.writeln(entry.pronunciation);
    }
    buffer.write(entry.translation);
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied "${entry.word}" to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OxfordColors.canvas,
      appBar: AppBar(
        title: const Text(
          'Dictionary Entry',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        actions: [
          if (onShareEntry != null)
            ValueListenableBuilder<String?>(
              valueListenable:
                  sharingIdListenable ?? const AlwaysStoppedAnimation(null),
              builder: (context, sharingId, _) {
                final isSharing = sharingId == entry.id;
                return IconButton(
                  tooltip: 'Share entry',
                  onPressed: isSharing ? null : () => onShareEntry!(entry),
                  icon: isSharing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.share_outlined, size: 20),
                );
              },
            ),
          IconButton(
            tooltip: 'Copy entry',
            onPressed: () => _copyEntry(context),
            icon: const Icon(Icons.copy_outlined, size: 20),
          ),
          ValueListenableBuilder<List<String>>(
            valueListenable: savedIdsListenable,
            builder: (context, savedIds, _) {
              final saved = savedIds.contains(entry.id);
              return IconButton(
                tooltip: saved ? 'Remove bookmark' : 'Bookmark word',
                onPressed: () => onToggleSaved(entry),
                icon: Icon(
                  saved ? Icons.bookmark : Icons.bookmark_border,
                  color: saved ? OxfordColors.gold : Colors.white,
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        children: [
          Container(
            color: OxfordColors.surface,
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.category.toLowerCase(),
                  style: const TextStyle(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                    color: OxfordColors.blue,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  entry.word,
                  style: GoogleFonts.merriweather(
                    fontSize: 30,
                    height: 1.28,
                    fontWeight: FontWeight.w700,
                    color: OxfordColors.ink,
                  ),
                ),
                if (entry.pronunciation?.isNotEmpty == true ||
                    entry.audioUrl?.isNotEmpty == true ||
                    entry.explanation?.isNotEmpty == true ||
                    onShareEntry != null) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      if (entry.audioUrl?.isNotEmpty == true)
                        ValueListenableBuilder<String?>(
                          valueListenable: playingIdListenable,
                          builder: (context, playingId, _) {
                            final isPlaying = playingId == entry.id;
                            return OutlinedButton.icon(
                              onPressed: () => onPlayAudio(entry),
                              icon: Icon(
                                isPlaying
                                    ? Icons.graphic_eq
                                    : Icons.volume_up_outlined,
                                size: 18,
                              ),
                              label: Text(isPlaying ? 'Playing' : 'Listen'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: OxfordColors.blue,
                                backgroundColor: OxfordColors.blueTint,
                                side: const BorderSide(
                                  color: Color(0xFFBFD4EE),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            );
                          },
                        ),
                      if (onShareEntry != null)
                        ValueListenableBuilder<String?>(
                          valueListenable: sharingIdListenable ??
                              const AlwaysStoppedAnimation(null),
                          builder: (context, sharingId, _) {
                            final isSharing = sharingId == entry.id;
                            return OutlinedButton.icon(
                              onPressed: isSharing
                                  ? null
                                  : () => onShareEntry!(entry),
                              icon: isSharing
                                  ? const SizedBox(
                                      width: 15,
                                      height: 15,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.share_outlined, size: 17),
                              label: Text(isSharing ? 'Sharing...' : 'Share'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: OxfordColors.navy,
                                backgroundColor: OxfordColors.canvas,
                                side: const BorderSide(
                                  color: OxfordColors.hairline,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            );
                          },
                        ),
                      if (entry.explanation?.isNotEmpty == true)
                        OutlinedButton.icon(
                          onPressed: () => showExplanationSheet(context, entry),
                          icon: const Icon(Icons.info_outline, size: 17),
                          label: const Text('Explanation'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: OxfordColors.navy,
                            backgroundColor: OxfordColors.canvas,
                            side: const BorderSide(
                              color: OxfordColors.hairline,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      if (entry.pronunciation?.isNotEmpty == true)
                        Text(
                          entry.pronunciation!,
                          style: const TextStyle(
                            fontSize: 15,
                            color: OxfordColors.mutedInk,
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 18),
                Text(
                  'MEANING',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: OxfordColors.mutedInk,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '1.',
                      style: GoogleFonts.merriweather(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: OxfordColors.navy,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.translation,
                        style: const TextStyle(
                          fontSize: 18,
                          height: 1.5,
                          color: OxfordColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Divider(),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 6,
                  children: [
                    Text(
                      'Lexicon: ${entry.source == 'dictionary' ? 'Amassoma Dictionary' : 'Approved Vocabulary'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: OxfordColors.mutedInk,
                      ),
                    ),
                    if (entry.authorUsername?.isNotEmpty == true)
                      Text(
                        'Contributor: ${entry.authorUsername}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: OxfordColors.mutedInk,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (nearbyEntries.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'NEARBY IN THE DICTIONARY',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: OxfordColors.mutedInk,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                    ),
              ),
            ),
            Container(
              color: OxfordColors.surface,
              child: Column(
                children: [
                  for (var i = 0; i < nearbyEntries.length; i++) ...[
                    if (i > 0) const Divider(indent: 20),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 2,
                      ),
                      title: Text(
                        nearbyEntries[i].word,
                        style: GoogleFonts.merriweather(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: OxfordColors.ink,
                        ),
                      ),
                      subtitle: Text(
                        nearbyEntries[i].translation,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: OxfordColors.mutedInk,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: OxfordColors.mutedInk,
                      ),
                      onTap: () => onOpenEntry(nearbyEntries[i]),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}
