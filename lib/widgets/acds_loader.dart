import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/oxford_theme.dart';

class AcdsLoader extends StatefulWidget {
  const AcdsLoader({
    super.key,
    this.label = 'Loading Amassoma lexicon...',
    this.compact = false,
    this.onDark = false,
  });

  final String? label;
  final bool compact;
  final bool onDark;

  @override
  State<AcdsLoader> createState() => _AcdsLoaderState();
}

class _AcdsLoaderState extends State<AcdsLoader>
    with SingleTickerProviderStateMixin {
  static const _letters = ['A', 'C', 'D', 'S'];

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _waveFor(int index, double t) {
    final start = index * 0.16;
    const span = 0.44;
    var local = (t - start) % 1.0;
    if (local < 0) local += 1.0;
    if (local > span) return 0.0;
    final phase = local / span;
    return Curves.easeInOut.transform(
      phase <= 0.5 ? phase * 2 : (1 - phase) * 2,
    );
  }

  @override
  Widget build(BuildContext context) {
    final fontSize = widget.compact ? 13.5 : 34.0;
    final letterSpacing = widget.compact ? 1.5 : 4.0;
    final baseColor = widget.onDark
        ? Colors.white.withValues(alpha: 0.45)
        : const Color(0xFF8C9AAD);
    final activeColor = widget.onDark ? OxfordColors.gold : OxfordColors.navy;

    return Semantics(
      label: widget.label ?? 'ACDS loading',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value;
              return Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(_letters.length, (index) {
                  final active = _waveFor(index, t);
                  final color = Color.lerp(baseColor, activeColor, active)!;

                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: widget.compact ? 0.5 : 1.5,
                    ),
                    child: Transform.translate(
                      offset: Offset(
                        0,
                        (widget.compact ? -2.5 : -6.0) * active,
                      ),
                      child: Transform.scale(
                        scale: 1.0 + ((widget.compact ? 0.08 : 0.12) * active),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _letters[index],
                              style: GoogleFonts.merriweather(
                                fontSize: fontSize,
                                fontWeight: FontWeight.w900,
                                letterSpacing: letterSpacing,
                                height: 1.1,
                                color: color,
                              ),
                            ),
                            SizedBox(height: widget.compact ? 2 : 4),
                            Container(
                              width: widget.compact ? 8 : 18,
                              height: widget.compact ? 2 : 3,
                              decoration: BoxDecoration(
                                color: OxfordColors.gold
                                    .withValues(alpha: active.clamp(0.0, 1.0)),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
          if (widget.label != null) ...[
            SizedBox(height: widget.compact ? 6 : 12),
            Text(
              widget.label!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: widget.compact ? 11.5 : 13,
                fontWeight: FontWeight.w600,
                color: widget.onDark
                    ? const Color(0xFFD0DCEB)
                    : OxfordColors.mutedInk,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
