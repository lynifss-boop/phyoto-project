import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/y2k_constants.dart';
import '../core/theme/y2k_theme.dart';
import '../models/booth_layout.dart';
import '../models/frame_template.dart';
import '../providers/booth_session_provider.dart';
import '../widgets/y2k_chrome_widgets.dart';
import 'booth_capture_screen.dart';
import 'local_gallery_screen.dart';

/// Step 1 — Halaman Utama, Pemilih Layout Grid (1x4, 2x2, 3x2),
/// Pemilih Template Frame Y2K, akses Galeri Lokal, dan tombol START BOOTH.
class HomeFrameSelectionScreen extends ConsumerWidget {
  const HomeFrameSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(boothSessionProvider);
    final notifier = ref.read(boothSessionProvider.notifier);

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF1A0E36),
                  Y2KColors.bgDark,
                  Color(0xFF0B0617),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Header Y2K Chrome Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Y2KChromeBox(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.camera_roll_rounded,
                          color: Y2KColors.neonPink,
                          size: 26,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Y2K PHOTOBOX',
                                style: Y2KTheme.pixelTitle(
                                  size: 13,
                                  color: Y2KColors.cyberCyan,
                                ),
                              ),
                              Text(
                                'DIGICAM EDITION • 2003',
                                style: Y2KTheme.lcdMono(
                                  size: 15,
                                  color: Y2KColors.acidLime,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Galeri Lokal',
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const LocalGalleryScreen(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.photo_library_rounded,
                            color: Y2KColors.acidLime,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Section 1: Layout Grid
                        Text(
                          '1. PILIH LAYOUT GRID',
                          style: Y2KTheme.pixelTitle(
                            size: 11,
                            color: Y2KColors.acidLime,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: BoothLayout.values.map((layout) {
                            final selected = session.layout == layout;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: layout == BoothLayout.values.last
                                      ? 0
                                      : 10,
                                ),
                                child: _LayoutCard(
                                  layout: layout,
                                  selected: selected,
                                  onTap: () => notifier.selectLayout(layout),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 22),

                        // Section 2: Template Frame Y2K
                        Text(
                          '2. PILIH TEMPLATE FRAME Y2K',
                          style: Y2KTheme.pixelTitle(
                            size: 11,
                            color: Y2KColors.cyberCyan,
                          ),
                        ),
                        const SizedBox(height: 10),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: Y2KConstants.frameTemplates.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.38,
                          ),
                          itemBuilder: (context, index) {
                            final template = Y2KConstants.frameTemplates[index];
                            final selected =
                                session.frameTemplate.id == template.id;
                            return _FrameTemplateCard(
                              template: template,
                              selected: selected,
                              onTap: () =>
                                  notifier.selectFrameTemplate(template),
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                // Footer CTA: START BOOTH
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Y2KPixelButton(
                    label: 'START BOOTH ★',
                    icon: Icons.play_arrow_rounded,
                    color: Y2KColors.neonPink,
                    expanded: true,
                    height: 54,
                    onPressed: () {
                      notifier.resetCapturedSlots();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const BoothCaptureScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const CrtScanlineOverlay(opacity: 0.06),
        ],
      ),
    );
  }
}

class _LayoutCard extends StatelessWidget {
  const _LayoutCard({
    required this.layout,
    required this.selected,
    required this.onTap,
  });

  final BoothLayout layout;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? Y2KColors.bgSurface : Y2KColors.bgPanel,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? Y2KColors.acidLime : Y2KColors.chromeDark,
            width: selected ? 2.5 : 1.5,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Y2KColors.acidLime.withOpacity(0.32),
                    blurRadius: 10,
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            SizedBox(
              height: 46,
              child: _MiniGridDiagram(
                cols: layout.columns,
                rows: layout.rows,
                active: selected,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              layout.label,
              textAlign: TextAlign.center,
              style: Y2KTheme.pixelTitle(
                size: 8.5,
                color: selected ? Y2KColors.acidLime : Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              layout.subtitle,
              textAlign: TextAlign.center,
              style: Y2KTheme.lcdMono(size: 13, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniGridDiagram extends StatelessWidget {
  const _MiniGridDiagram({
    required this.cols,
    required this.rows,
    required this.active,
  });

  final int cols;
  final int rows;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final cellColor = active ? Y2KColors.cyberCyan : Y2KColors.chromeMid;
    return AspectRatio(
      aspectRatio: cols / rows,
      child: Column(
        children: [
          for (int r = 0; r < rows; r++) ...[
            Expanded(
              child: Row(
                children: [
                  for (int c = 0; c < cols; c++) ...[
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: cellColor.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    if (c < cols - 1) const SizedBox(width: 2),
                  ],
                ],
              ),
            ),
            if (r < rows - 1) const SizedBox(height: 2),
          ],
        ],
      ),
    );
  }
}

class _FrameTemplateCard extends StatelessWidget {
  const _FrameTemplateCard({
    required this.template,
    required this.selected,
    required this.onTap,
  });

  final FrameTemplate template;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? Y2KColors.cyberCyan : Y2KColors.chromeDark,
            width: selected ? 3 : 1.5,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Y2KColors.cyberCyan.withOpacity(0.35),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildPatternPreview(),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.1),
                      Colors.black.withOpacity(0.75),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.72),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        template.tag,
                        style: Y2KTheme.lcdMono(
                          size: 12,
                          color: Y2KColors.acidLime,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            template.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Y2KTheme.pixelTitle(
                              size: 8.5,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (selected)
                          const Icon(
                            Icons.check_circle,
                            color: Y2KColors.cyberCyan,
                            size: 18,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPatternPreview() {
    switch (template.patternType) {
      case FramePatternType.solidPastel:
        return ColoredBox(color: template.primaryColor);
      case FramePatternType.y2kGradient:
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [template.primaryColor, template.secondaryColor],
            ),
          ),
        );
      case FramePatternType.checkerboard:
        return CustomPaint(
          painter: _MiniCheckerPainter(
            a: template.primaryColor,
            b: template.secondaryColor,
          ),
        );
      case FramePatternType.retroMagazine:
        return Container(
          decoration: BoxDecoration(
            color: template.primaryColor,
            border: Border.all(color: template.secondaryColor, width: 6),
          ),
          child: Center(
            child: Text(
              template.magazineHeadline ?? 'POP★ZINE',
              style: Y2KTheme.pixelTitle(
                size: 8,
                color: template.secondaryColor,
              ),
            ),
          ),
        );
    }
  }
}

class _MiniCheckerPainter extends CustomPainter {
  const _MiniCheckerPainter({required this.a, required this.b});

  final Color a;
  final Color b;

  @override
  void paint(Canvas canvas, Size size) {
    const s = 14.0;
    final pA = Paint()..color = a;
    final pB = Paint()..color = b;
    for (int r = 0; r < (size.height / s).ceil(); r++) {
      for (int c = 0; c < (size.width / s).ceil(); c++) {
        canvas.drawRect(
          Rect.fromLTWH(c * s, r * s, s, s),
          (r + c).isEven ? pA : pB,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MiniCheckerPainter oldDelegate) =>
      oldDelegate.a != a || oldDelegate.b != b;
}
