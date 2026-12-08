/// Pilihan layout grid photo strip yang tersedia di booth.
enum BoothLayout {
  strip1x4(
    id: '1x4',
    label: '1x4 STRIP',
    subtitle: '4 Pose Klasik',
    columns: 1,
    rows: 4,
    slotCount: 4,
    aspectRatio: 0.36,
  ),
  grid2x2(
    id: '2x2',
    label: '2x2 GRID',
    subtitle: '4 Pose Kotak',
    columns: 2,
    rows: 2,
    slotCount: 4,
    aspectRatio: 0.78,
  ),
  grid3x2(
    id: '3x2',
    label: '3x2 MEGA',
    subtitle: '6 Pose Seru',
    columns: 2,
    rows: 3,
    slotCount: 6,
    aspectRatio: 0.62,
  );

  const BoothLayout({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.columns,
    required this.rows,
    required this.slotCount,
    required this.aspectRatio,
  });

  final String id;
  final String label;
  final String subtitle;
  final int columns;
  final int rows;
  final int slotCount;
  final double aspectRatio;
}
