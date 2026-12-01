import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/oxford_theme.dart';
import '../widgets/acds_logo.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.onContinue,
    this.isReview = false,
  });

  final VoidCallback onContinue;
  final bool isReview;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OxfordColors.canvas,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: OxfordColors.navy,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const AcdsLogo(size: 64),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Text(
                            'AMASSOMA · BAYELSA',
                            style: TextStyle(
                              color: Color(0xFFB7C9E2),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                        if (isReview)
                          IconButton(
                            tooltip: 'Close',
                            onPressed: onContinue,
                            color: Colors.white,
                            icon: const Icon(Icons.close),
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Amassoma Dictionary',
                      style: GoogleFonts.merriweather(
                        color: Colors.white,
                        fontSize: 28,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'A simple mobile dictionary for the Amassoma (Izon) language.',
                      style: TextStyle(
                        color: Color(0xFFD6E2F0),
                        fontSize: 15,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: OxfordColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: OxfordColors.hairline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: OxfordColors.goldTint,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.account_balance_outlined,
                              color: OxfordColors.gold,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'COURTESY OF',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                                color: OxfordColors.gold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Amassoma Cultural & Development Society (ACDS)',
                        style: GoogleFonts.merriweather(
                          fontSize: 18,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                          color: OxfordColors.navy,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'This dictionary application is a product of the Amassoma Cultural & Development Society (ACDS), dedicated to preserving, teaching, and passing down the Amassoma language.',
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.5,
                          color: OxfordColors.mutedInk,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const _OnboardingFeature(
                  icon: Icons.search,
                  title: 'Amassoma ↔ English Lookup',
                  subtitle:
                      'Search words and phrases in either language, with quick keys for ẹ, ọ, gb, kp, gh, and tone marks.',
                ),
                const SizedBox(height: 10),
                const _OnboardingFeature(
                  icon: Icons.record_voice_over_outlined,
                  title: 'Alphabets & Pronunciation',
                  subtitle:
                      'Explore all 28 letters of the Amassoma alphabet with offline audio recordings.',
                ),
                const SizedBox(height: 10),
                const _OnboardingFeature(
                  icon: Icons.bookmark_border,
                  title: 'Bookmarks & Offline Cache',
                  subtitle:
                      'Save favourite words and keep the last loaded lexicon available on your device.',
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onContinue,
                  style: FilledButton.styleFrom(
                    backgroundColor: OxfordColors.navy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    isReview ? 'Back to Dictionary' : 'Open Dictionary',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingFeature extends StatelessWidget {
  const _OnboardingFeature({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: OxfordColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: OxfordColors.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: OxfordColors.blueTint,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: OxfordColors.navy),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: OxfordColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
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
      ),
    );
  }
}
