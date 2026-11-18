// hace cuanto
String timeAgo(DateTime date, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(date);

  if (diff.inMinutes < 1) return 'hace un momento';
  if (diff.inHours < 1) return _plural(diff.inMinutes, 'minuto');
  if (diff.inDays < 1) return _plural(diff.inHours, 'hora');
  if (diff.inDays < 7) return _plural(diff.inDays, 'día');
  if (diff.inDays < 30) return _plural(diff.inDays ~/ 7, 'semana');
  if (diff.inDays < 365) {
    final months = diff.inDays ~/ 30;
    return months == 1 ? 'hace 1 mes' : 'hace $months meses';
  }
  return _plural(diff.inDays ~/ 365, 'año');
}

String _plural(int n, String word) => n == 1 ? 'hace 1 $word' : 'hace $n ${word}s';

// numero corto
String compactCount(int n) {
  if (n < 1000) return '$n';
  if (n < 1000000) return '${_oneDecimal(n / 1000)}K';
  return '${_oneDecimal(n / 1000000)}M';
}

String _oneDecimal(double value) {
  final text = value.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

// vistas
String viewsLabel(int n) => n == 1 ? '1 vista' : '${compactCount(n)} vistas';

// duracion mm ss
String durationLabel(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  final ss = s.toString().padLeft(2, '0');
  if (h > 0) return '$h:${m.toString().padLeft(2, '0')}:$ss';
  return '$m:$ss';
}

// tamano de archivo
String fileSizeLabel(int bytes) {
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
}
