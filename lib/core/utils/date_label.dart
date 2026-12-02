const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String _two(int n) => n.toString().padLeft(2, '0');

/// "Hari ini, 14:32", "Kemarin, 09:05", or "12 Nov 2026, 14:32".
String scanTimeLabel(DateTime time, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final local = time.toLocal();
  final clock = '${_two(local.hour)}:${_two(local.minute)}';

  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(local.year, local.month, local.day);
  final daysAgo = today.difference(day).inDays;

  if (daysAgo == 0) return 'Hari ini, $clock';
  if (daysAgo == 1) return 'Kemarin, $clock';
  return '${local.day} ${_months[local.month - 1]} ${local.year}, $clock';
}
