import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/dictionary_entry.dart';
import '../theme/oxford_theme.dart';

class EntryListTile extends StatelessWidget {
  const EntryListTile({
    super.key,
    required this.entry,
    required this.isSaved,
    required this.isPlaying,
    required this.onTap,
    required this.onToggleSaved,
    this.onPlayAudio,
    this.englishPrimary = false,
  });

  final DictionaryEntry entry;
  final bool isSaved;
  final bool isPlaying;
  final VoidCallback onTap;
  final VoidCallback onToggleSaved;
  final VoidCallback? onPlayAudio;
  final bool englishPrimary;

  @override
  Widget build(BuildContext context) {
    final primaryText = englishPrimary ? entry.translation : entry.word;
    final secondaryText = englishPrimary ? entry.word : entry.translation;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 13, 8, 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          primaryText,
                          style: GoogleFonts.merriweather(
                            fontSize: 16.5,
                            height: 1.35,
                            fontWeight: FontWeight.w700,
                            color: OxfordColors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        entry.category.toLowerCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: OxfordColors.blue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  if (!englishPrimary &&
                      entry.pronunciation?.isNotEmpty == true) ...[
                    const SizedBox(height: 2),
                    Text(
                      entry.pronunciation!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: OxfordColors.mutedInk,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    secondaryText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      fontWeight:
                          englishPrimary ? FontWeight.w600 : FontWeight.w400,
                      color: englishPrimary
                          ? OxfordColors.navy
                          : const Color(0xFF334155),
                    ),
                  ),
                ],
              ),
            ),
            if (entry.audioUrl?.isNotEmpty == true && onPlayAudio != null)
              IconButton(
                tooltip: isPlaying ? 'Playing pronunciation' : 'Listen',
                visualDensity: VisualDensity.compact,
                onPressed: onPlayAudio,
                color: OxfordColors.blue,
                icon: Icon(
                  isPlaying ? Icons.graphic_eq : Icons.volume_up_outlined,
                  size: 20,
                ),
              ),
            IconButton(
              tooltip: isSaved ? 'Remove bookmark' : 'Bookmark word',
              visualDensity: VisualDensity.compact,
              onPressed: onToggleSaved,
              color: isSaved ? OxfordColors.gold : OxfordColors.mutedInk,
              icon: Icon(
                isSaved ? Icons.bookmark : Icons.bookmark_border,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
