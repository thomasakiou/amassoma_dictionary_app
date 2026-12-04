import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/dictionary_entry.dart';
import '../theme/oxford_theme.dart';

Future<void> showExplanationSheet(
  BuildContext context,
  DictionaryEntry entry,
) {
  final explanation = entry.explanation?.trim();
  if (explanation == null || explanation.isEmpty) {
    return Future.value();
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: OxfordColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (context) {
      return SafeArea(
        top: false,
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.55,
          minChildSize: 0.35,
          maxChildSize: 0.85,
          builder: (context, scrollController) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 10, bottom: 6),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: OxfordColors.hairline,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.word,
                              style: GoogleFonts.merriweather(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: OxfordColors.ink,
                              ),
                            ),
                            if (entry.pronunciation?.isNotEmpty == true) ...[
                              const SizedBox(height: 2),
                              Text(
                                entry.pronunciation!,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: OxfordColors.mutedInk,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                    children: [
                      Text(
                        'EXPLANATION',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: OxfordColors.navy,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                            ),
                      ),
                      const SizedBox(height: 10),
                      SelectableText(
                        explanation,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: OxfordColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );
    },
  );
}
