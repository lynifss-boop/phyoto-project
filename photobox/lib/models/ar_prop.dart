/// Aksesoris AR Face Tracking yang ditempelkan di wajah secara real-time.
enum ArPropType {
  none(id: 'none', label: 'OFF', iconLabel: '∅'),
  pixelGlasses(id: 'pixel_glasses', label: 'PIXEL SHADES', iconLabel: '🕶'),
  starHeadband(id: 'star_headband', label: 'STAR BANDO', iconLabel: '⭐'),
  sparkleAura(id: 'sparkle_aura', label: 'Y2K SPARKLE', iconLabel: '✨');

  const ArPropType({
    required this.id,
    required this.label,
    required this.iconLabel,
  });

  final String id;
  final String label;
  final String iconLabel;
}
