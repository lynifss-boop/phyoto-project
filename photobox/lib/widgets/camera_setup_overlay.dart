import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/y2k_theme.dart';
import '../models/ar_prop.dart';
import '../models/color_filter_preset.dart';
import '../providers/booth_session_provider.dart';
import 'y2k_chrome_widgets.dart';

/// Step 2 — Overlay pengaturan Filter Warna, Film Grain, AR Props, dan Mode Boomerang
/// yang tampil di atas Live Camera Preview sebelum hitung mundur dimulai.
class CameraSetupOverlay extends ConsumerWidget {
  const CameraSetupOverlay({
    super.key,
    required this.onStartSession,
    required this.onFlipCamera,
    required this.isSingleRetake,
  });

  final VoidCallback onStartSession;
  final VoidCallback onFlipCamera;
  final bool isSingleRetake;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(boothSessionProvider);
    final notifier = ref.read(boothSessionProvider.notifier);

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Baris kontrol atas: Flip kamera, Film Grain, AR On/Off, Boomerang
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 46, 12, 0),
          child: Row(
            children: [
              _MiniToggleChip(
                label: 'FLIP',
                icon: Icons.cameraswitch_rounded,
                active: false,
                onTap: onFlipCamera,
              ),
              const SizedBox(width: 6),
              _MiniToggleChip(
                label: 'GRAIN',
                icon: Icons.grain,
                active: session.filmGrainEnabled,
                activeColor: Y2KColors.acidLime,
                onTap: notifier.toggleFilmGrain,
              ),
              const SizedBox(width: 6),
              _MiniToggleChip(
                label: session.arEnabled ? 'AR ON' : 'AR OFF',
                icon: Icons.face_retouching_natural,
                active: session.arEnabled,
                activeColor: Y2KColors.cyberCyan,
                onTap: notifier.toggleAr,
              ),
              const Spacer(),
              _MiniToggleChip(
                label: 'BOOMERANG',
                icon: Icons.all_inclusive,
                active: session.boomerangMode,
                activeColor: Y2KColors.neonPink,
                onTap: notifier.toggleBoomerangMode,
              ),
            ],
          ),
        ),

        // Panel bawah: AR Props + Live Filter + Tombol Jepret
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Y2KColors.bgDark.withOpacity(0.88),
                Y2KColors.bgDark,
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pemilih AR Props
              Text(
                'AR FACE PROPS',
                style: Y2KTheme.lcdMono(
                  size: 14,
                  color: Y2KColors.cyberCyan,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: ArPropType.values.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final prop = ArPropType.values[index];
                    final selected = session.arEnabled &&
                        session.arProp == prop;
                    return GestureDetector(
                      onTap: () => notifier.selectArProp(prop),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? Y2KColors.cyberCyan
                              : Y2KColors.bgPanel,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: selected
                                ? Colors.white
                                : Y2KColors.chromeMid,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          '${prop.iconLabel} ${prop.label}',
                          style: Y2KTheme.retroMono(
                            size: 11,
                            color: selected ? Colors.black : Colors.white,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),

              // Pemilih Live Color Filter
              Text(
                'DIGICAM COLOR FILTER',
                style: Y2KTheme.lcdMono(
                  size: 14,
                  color: Y2KColors.acidLime,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: ColorFilterPreset.values.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final preset = ColorFilterPreset.values[index];
                    final selected = session.filterPreset == preset;
                    return GestureDetector(
                      onTap: () => notifier.selectFilter(preset),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? preset.badgeColor
                              : Y2KColors.bgPanel,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: selected
                                ? Colors.white
                                : Y2KColors.chromeDark,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          preset.label,
                          style: Y2KTheme.retroMono(
                            size: 11,
                            color: selected ? Colors.black : Colors.white,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),

              Y2KPixelButton(
                label: isSingleRetake
                    ? 'RETAKE SLOT INI'
                    : 'MULAI (${session.layout.slotCount} POSE)',
                icon: Icons.camera_alt_rounded,
                color: Y2KColors.neonPink,
                expanded: true,
                height: 50,
                onPressed: onStartSession,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniToggleChip extends StatelessWidget {
  const _MiniToggleChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.activeColor = Y2KColors.neonPink,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: active ? activeColor : Colors.black.withOpacity(0.68),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: active ? Colors.white : Y2KColors.chromeMid,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: active ? Colors.black : Colors.white,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: Y2KTheme.retroMono(
                size: 10,
                color: active ? Colors.black : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
