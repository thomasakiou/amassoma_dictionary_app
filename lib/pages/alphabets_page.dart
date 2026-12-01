import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/oxford_theme.dart';

enum AlphabetGroup { all, vowels, consonants, digraphs }

class AmassomaLetter {
  const AmassomaLetter({
    required this.upper,
    required this.lower,
    required this.audioFile,
    required this.group,
    required this.pronunciationHint,
  });

  final String upper;
  final String lower;
  final String audioFile;
  final AlphabetGroup group;
  final String pronunciationHint;
}

const List<AmassomaLetter> amassomaAlphabet = [
  AmassomaLetter(
    upper: 'A',
    lower: 'a',
    audioFile: 'a.mp3',
    group: AlphabetGroup.vowels,
    pronunciationHint: 'Open vowel, like "a" in father',
  ),
  AmassomaLetter(
    upper: 'B',
    lower: 'b',
    audioFile: 'b.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Voiced bilabial stop, like "b" in boat',
  ),
  AmassomaLetter(
    upper: 'D',
    lower: 'd',
    audioFile: 'd.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Voiced alveolar stop, like "d" in day',
  ),
  AmassomaLetter(
    upper: 'E',
    lower: 'e',
    audioFile: 'e.mp3',
    group: AlphabetGroup.vowels,
    pronunciationHint: 'Close-mid vowel, like "ay" without glide',
  ),
  AmassomaLetter(
    upper: 'Ẹ',
    lower: 'ẹ',
    audioFile: 'ẹ.mp3',
    group: AlphabetGroup.vowels,
    pronunciationHint: 'Open-mid dotted vowel, like "e" in bed',
  ),
  AmassomaLetter(
    upper: 'F',
    lower: 'f',
    audioFile: 'f.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Voiceless fricative, like "f" in far',
  ),
  AmassomaLetter(
    upper: 'G',
    lower: 'g',
    audioFile: 'g.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Hard "g", as in go',
  ),
  AmassomaLetter(
    upper: 'H',
    lower: 'h',
    audioFile: 'h.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Glottal fricative, like "h" in house',
  ),
  AmassomaLetter(
    upper: 'I',
    lower: 'i',
    audioFile: 'i.mp3',
    group: AlphabetGroup.vowels,
    pronunciationHint: 'Close front vowel, like "ee" in see',
  ),
  AmassomaLetter(
    upper: 'J',
    lower: 'j',
    audioFile: 'j.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Voiced affricate, like "j" in joy',
  ),
  AmassomaLetter(
    upper: 'K',
    lower: 'k',
    audioFile: 'k.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Voiceless velar stop, like "k" in key',
  ),
  AmassomaLetter(
    upper: 'L',
    lower: 'l',
    audioFile: 'l.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Lateral consonant, like "l" in leaf',
  ),
  AmassomaLetter(
    upper: 'M',
    lower: 'm',
    audioFile: 'm.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Bilabial nasal, like "m" in man',
  ),
  AmassomaLetter(
    upper: 'N',
    lower: 'n',
    audioFile: 'n.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Alveolar nasal, like "n" in name',
  ),
  AmassomaLetter(
    upper: 'O',
    lower: 'o',
    audioFile: 'o.mp3',
    group: AlphabetGroup.vowels,
    pronunciationHint: 'Close-mid back vowel, like "o" in go (pure)',
  ),
  AmassomaLetter(
    upper: 'Ọ',
    lower: 'ọ',
    audioFile: 'ọ.MP3',
    group: AlphabetGroup.vowels,
    pronunciationHint: 'Open-mid dotted vowel, like "aw" in law',
  ),
  AmassomaLetter(
    upper: 'P',
    lower: 'p',
    audioFile: 'p.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Voiceless bilabial stop, like "p" in pan',
  ),
  AmassomaLetter(
    upper: 'R',
    lower: 'r',
    audioFile: 'r.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Tapped or rolled "r"',
  ),
  AmassomaLetter(
    upper: 'S',
    lower: 's',
    audioFile: 's.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Voiceless sibilant, like "s" in sun',
  ),
  AmassomaLetter(
    upper: 'T',
    lower: 't',
    audioFile: 't.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Voiceless alveolar stop, like "t" in tea',
  ),
  AmassomaLetter(
    upper: 'U',
    lower: 'u',
    audioFile: 'u.mp3',
    group: AlphabetGroup.vowels,
    pronunciationHint: 'Close back vowel, like "oo" in moon',
  ),
  AmassomaLetter(
    upper: 'V',
    lower: 'v',
    audioFile: 'v.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Voiced labiodental fricative, like "v" in vine',
  ),
  AmassomaLetter(
    upper: 'W',
    lower: 'w',
    audioFile: 'w.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Labial-velar glide, like "w" in water',
  ),
  AmassomaLetter(
    upper: 'Y',
    lower: 'y',
    audioFile: 'y.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Palatal glide, like "y" in yes',
  ),
  AmassomaLetter(
    upper: 'Z',
    lower: 'z',
    audioFile: 'z.mp3',
    group: AlphabetGroup.consonants,
    pronunciationHint: 'Voiced sibilant, like "z" in zero',
  ),
  AmassomaLetter(
    upper: 'GB',
    lower: 'gb',
    audioFile: 'gb.mp3',
    group: AlphabetGroup.digraphs,
    pronunciationHint: 'Labial-velar voiced stop (g + b spoken together)',
  ),
  AmassomaLetter(
    upper: 'KP',
    lower: 'kp',
    audioFile: 'kp.mp3',
    group: AlphabetGroup.digraphs,
    pronunciationHint: 'Labial-velar voiceless stop (k + p spoken together)',
  ),
  AmassomaLetter(
    upper: 'GH',
    lower: 'gh',
    audioFile: 'gh.mp3',
    group: AlphabetGroup.digraphs,
    pronunciationHint: 'Voiced velar fricative digraph',
  ),
];

class AlphabetsPage extends StatefulWidget {
  const AlphabetsPage({
    super.key,
    required this.playingLetter,
    required this.onPlayLetter,
    required this.onBrowseLetter,
  });

  final String? playingLetter;
  final ValueChanged<AmassomaLetter> onPlayLetter;
  final ValueChanged<String> onBrowseLetter;

  @override
  State<AlphabetsPage> createState() => _AlphabetsPageState();
}

class _AlphabetsPageState extends State<AlphabetsPage> {
  AlphabetGroup _group = AlphabetGroup.all;
  AmassomaLetter? _selectedLetter;

  List<AmassomaLetter> get _visibleLetters {
    if (_group == AlphabetGroup.all) return amassomaAlphabet;
    return amassomaAlphabet.where((l) => l.group == _group).toList();
  }

  String _groupLabel(AlphabetGroup group) => switch (group) {
        AlphabetGroup.all => 'All (28)',
        AlphabetGroup.vowels => 'Vowels (7)',
        AlphabetGroup.consonants => 'Consonants (18)',
        AlphabetGroup.digraphs => 'Digraphs (3)',
      };

  String _typeLabel(AlphabetGroup group) => switch (group) {
        AlphabetGroup.vowels => 'Vawẹli (Vowel)',
        AlphabetGroup.consonants => 'Kọnsonanti (Consonant)',
        AlphabetGroup.digraphs => 'Digraph',
        AlphabetGroup.all => '',
      };

  @override
  Widget build(BuildContext context) {
    final active = _selectedLetter;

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
                'Amasomọ Gẹ / Go Yibo',
                style: GoogleFonts.merriweather(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                '28-letter Amassoma alphabet. Tap any letter to hear its pronunciation.',
                style: TextStyle(
                  color: Color(0xFFD0DCEB),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        Container(
          color: OxfordColors.surface,
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: AlphabetGroup.values.map((group) {
                final selected = _group == group;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_groupLabel(group)),
                    selected: selected,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _group = group),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : OxfordColors.ink,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                    backgroundColor: OxfordColors.canvas,
                    selectedColor: OxfordColors.navy,
                    side: BorderSide(
                      color: selected
                          ? OxfordColors.navy
                          : OxfordColors.hairline,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const Divider(),
        if (active != null) ...[
          Container(
            color: OxfordColors.blueTint,
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: OxfordColors.navy,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    active.upper,
                    style: GoogleFonts.merriweather(
                      color: Colors.white,
                      fontSize: active.upper.length > 1 ? 17 : 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${active.upper} ${active.lower} · ${_typeLabel(active.group)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: OxfordColors.navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        active.pronunciationHint,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: OxfordColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => widget.onBrowseLetter(active.upper),
                  style: TextButton.styleFrom(
                    foregroundColor: OxfordColors.blue,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text(
                    'Words →',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
        ],
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _visibleLetters.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 108,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.96,
                ),
                itemBuilder: (context, index) {
                  final letter = _visibleLetters[index];
                  final isPlaying = widget.playingLetter == letter.upper;
                  final isSelected = _selectedLetter?.upper == letter.upper;
                  return _letterTile(
                    letter: letter,
                    isPlaying: isPlaying,
                    isSelected: isSelected,
                  );
                },
              ),
              const SizedBox(height: 22),
              _orthographyGuide(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _letterTile({
    required AmassomaLetter letter,
    required bool isPlaying,
    required bool isSelected,
  }) {
    final highlighted = isPlaying || isSelected;
    return Material(
      color: isPlaying ? OxfordColors.navy : OxfordColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: highlighted ? OxfordColors.navy : OxfordColors.hairline,
          width: highlighted ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          setState(() => _selectedLetter = letter);
          widget.onPlayLetter(letter);
        },
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    letter.group == AlphabetGroup.vowels
                        ? 'V'
                        : letter.group == AlphabetGroup.digraphs
                            ? 'DG'
                            : 'C',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isPlaying
                          ? const Color(0xFFBFD4EE)
                          : OxfordColors.mutedInk,
                    ),
                  ),
                  Icon(
                    isPlaying ? Icons.graphic_eq : Icons.volume_up_outlined,
                    size: 16,
                    color: isPlaying ? Colors.white : OxfordColors.blue,
                  ),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      letter.upper,
                      style: GoogleFonts.merriweather(
                        fontSize: letter.upper.length > 1 ? 18 : 22,
                        fontWeight: FontWeight.w700,
                        color: isPlaying ? Colors.white : OxfordColors.ink,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      letter.lower,
                      style: GoogleFonts.merriweather(
                        fontSize: letter.lower.length > 1 ? 13 : 15,
                        fontWeight: FontWeight.w400,
                        color: isPlaying
                            ? const Color(0xFFD0DCEB)
                            : OxfordColors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _orthographyGuide() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: OxfordColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: OxfordColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PRONUNCIATION NOTES',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: OxfordColors.navy,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                ),
          ),
          const SizedBox(height: 10),
          const _GuideRow(
            badge: 'Ẹ  Ọ',
            title: 'Sub-dotted vowels',
            description:
                'The dot beneath Ẹ and Ọ marks a more open vowel quality than plain E and O.',
          ),
          const SizedBox(height: 10),
          const _GuideRow(
            badge: 'GB  KP  GH',
            title: 'Digraphs (single sounds)',
            description:
                'Two-letter combinations that represent one unified sound in Amassoma/Izon.',
          ),
          const SizedBox(height: 10),
          const _GuideRow(
            badge: '´   `',
            title: 'Tone marks in spelling',
            description:
                'High (´) and low (`) accents distinguish words that otherwise share the same letters.',
          ),
        ],
      ),
    );
  }
}

class _GuideRow extends StatelessWidget {
  const _GuideRow({
    required this.badge,
    required this.title,
    required this.description,
  });

  final String badge;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          constraints: const BoxConstraints(minWidth: 68),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: OxfordColors.blueTint,
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.center,
          child: Text(
            badge,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: OxfordColors.navy,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: OxfordColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  color: OxfordColors.mutedInk,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
